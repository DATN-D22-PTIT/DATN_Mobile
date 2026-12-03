import 'dart:async';

import 'package:datn_utilities/index.dart';

import '../model/map_selection_model.dart';
import '../model/map_simulation_model.dart';
import '../model/map_weather_model.dart';
import '../service/weather_map_service.dart';

/// Mô phỏng What-if trên bản đồ (Figma "Bản đồ – Mô phỏng What-if theo tỉnh"):
/// bảng chi tiết -> "Mô phỏng" -> sửa 6 thông số -> "Bắt đầu" -> theo dõi tiến
/// độ -> kết quả tô lên bản đồ -> "Dừng mô phỏng".
///
/// Backend chỉ chạy theo cả tỉnh (vùng PROVINCE): chọn xã thì mô phỏng tỉnh
/// chứa xã đó. Chỉ RESEARCHER / ADMIN được gọi /simulation.
mixin MapSimulationMixin on BaseRepository<WeatherMapService> {
  // Do WeatherMapRepositories cung cấp.
  MapSelectionModel? get selection;
  String get layerMetricField;
  bool get isDisposed;
  void pause();
  void onSimulationOverlayChanged();

  static const Duration pollInterval = Duration(milliseconds: 1500);
  static const Duration resultPlayStep = Duration(milliseconds: 900);
  static const int simulationHours = 24;

  bool canSimulate = false;

  MapSimulationModel? _draft;
  SimulationPhase _phase = SimulationPhase.editing;
  Map<String, SimulationParamSpec> simSpecs =
      Map.of(SimulationParamSpec.defaults);
  bool _specsLoaded = false;

  /// Lý do chưa chạy được (banner vàng, khoá "Bắt đầu").
  String? simUnavailable;

  /// Lỗi khi gửi / chạy (phiên thất bại).
  String? simError;
  SimulationSessionModel? simSession;
  SimulationSeriesModel? simSeries;
  int simHourIndex = 0;
  bool simPlaying = false;

  String? _scenarioId;
  Timer? _pollTimer;
  Timer? _playTimer;
  int _runToken = 0;

  /// Kiểm tra quyền một lần khi mở bản đồ (ẩn nút với tài khoản thường).
  Future<void> loadSimulationAccess() async {
    final List<String> roles = await AccessRoles.current();
    final bool can = AccessRoles.canResearch(roles);
    if (can == canSimulate || isDisposed) return;
    canSimulate = can;
    notifyListeners();
  }

  /// Bản nháp của nơi đang chọn; chọn nơi khác thì tự hết hiệu lực.
  MapSimulationModel? get simulation {
    final MapSimulationModel? s = _draft;
    return s != null && s.selectionToken == selection?.token ? s : null;
  }

  SimulationPhase get simPhase => _phase;

  bool get simShowingResult =>
      simulation != null &&
      _phase == SimulationPhase.result &&
      (simSeries?.hours.isNotEmpty ?? false);

  SimulationHourModel? get simHour {
    final List<SimulationHourModel>? hours = simSeries?.hours;
    if (!simShowingResult || hours == null) return null;
    return hours[simHourIndex.clamp(0, hours.length - 1)];
  }

  /// Mã tỉnh đang tô kết quả (null = không ở chế độ kết quả).
  String? get simOverlayRegion =>
      simShowingResult ? simulation!.regionCode : null;

  /// Màu tỉnh theo kết quả giờ đang xem; lớp không có trong mô phỏng -> rỗng.
  Map<String, double>? get simOverlayValues {
    final SimulationHourModel? h = simHour;
    if (h == null) return null;
    final double? v = h.predicted.byLayerField(layerMetricField);
    return v == null ? const {} : {simulation!.regionCode: v};
  }

  /// Lớp bản đồ đang chọn có trong kết quả mô phỏng không (UV, dông: không).
  bool get simLayerSupported =>
      simHour?.predicted.byLayerField(layerMetricField) != null;

  SimulationParamSpec specOf(SimulationParam p) =>
      simSpecs[p.key] ?? SimulationParamSpec.defaults[p.key]!;

  /// Bấm "Mô phỏng": dừng phát dự báo, chốt số liệu đang xem làm gốc.
  void startSimulationEdit() {
    final MapSelectionModel? s = selection;
    final WeatherMetricsModel? metrics = s?.metrics;
    final String? region = s?.provinceCode;
    if (s == null ||
        metrics == null ||
        region == null ||
        !s.hasWeather ||
        s.loading) {
      return;
    }
    pause();
    _stopTimers();
    _runToken++;
    _draft = MapSimulationModel(
      selectionToken: s.token,
      regionCode: region,
      placeName: s.kind == MapSelectionKind.province
          ? s.title
          : (s.subtitle ?? s.title),
      base: metrics,
    );
    _phase = SimulationPhase.editing;
    simUnavailable = null;
    simError = null;
    simSession = null;
    simSeries = null;
    _scenarioId = null;
    notifyListeners();
    _loadSpecs();
    _checkAvailability();
  }

  void setSimulationAdjust(SimulationParam p, double value) {
    final MapSimulationModel? s = simulation;
    if (s == null || _phase != SimulationPhase.editing) return;
    _draft = s.withAdjust(p, specOf(p).snap(value));
    _scenarioId = null;
    notifyListeners();
  }

  void resetSimulation() {
    final MapSimulationModel? s = simulation;
    if (s == null || !s.hasChanges) return;
    _draft = s.cleared();
    _scenarioId = null;
    notifyListeners();
  }

  /// "Hủy" (chế độ sửa) hoặc "Dừng mô phỏng" (đang chạy / kết quả).
  void cancelSimulation() {
    if (_draft == null) return;
    final bool hadOverlay = simShowingResult;
    _stopTimers();
    _runToken++;
    _draft = null;
    _phase = SimulationPhase.editing;
    simSession = null;
    simSeries = null;
    simError = null;
    simUnavailable = null;
    simPlaying = false;
    notifyListeners();
    if (hadOverlay) onSimulationOverlayChanged();
  }

  /// Thất bại -> quay về sửa thông số (giữ mức đã chỉnh).
  void backToSimulationEdit() {
    if (simulation == null) return;
    _stopTimers();
    _runToken++;
    _phase = SimulationPhase.editing;
    simError = null;
    simSession = null;
    notifyListeners();
  }

  /// "Bắt đầu" / "Thử lại": kiểm tra availability, tạo kịch bản (một lần cho
  /// mỗi bộ thông số), chạy rồi theo dõi tiến độ.
  Future<void> startSimulation() async {
    final MapSimulationModel? s = simulation;
    if (s == null || !s.hasChanges) return;
    if (_phase == SimulationPhase.checking ||
        _phase == SimulationPhase.running) {
      return;
    }
    final int token = ++_runToken;
    _phase = SimulationPhase.checking;
    simError = null;
    simUnavailable = null;
    simSession = null;
    notifyListeners();
    try {
      final SimulationAvailability a =
          await service.getSimulationAvailability();
      if (_stale(token)) return;
      if (!a.available) {
        simUnavailable = a.message;
        _phase = SimulationPhase.editing;
        notifyListeners();
        return;
      }
      final DateTime now = DateTime.now();
      final DateTime start = DateTime(now.year, now.month, now.day, now.hour);
      _scenarioId ??= await service.createSimulationScenario(
        name:
            '${s.placeName} · ${formatHour(start)} ${start.day}/${start.month}',
        regionCode: s.regionCode,
        start: start,
        hours: simulationHours,
        adjustedParams: s.toAdjustedParams(),
      );
      if (_stale(token)) return;
      final SimulationSessionModel session =
          await service.runSimulationScenario(_scenarioId!);
      if (_stale(token)) return;
      simSession = session;
      _phase = SimulationPhase.running;
      notifyListeners();
      _poll(token);
    } on DioException catch (e) {
      if (_stale(token)) return;
      _fail(_dioMessage(e));
    } catch (_) {
      if (_stale(token)) return;
      _fail(LocaleKeys.mapSimError);
    }
  }

  void seekSimulationHour(int index) {
    final int n = simSeries?.hours.length ?? 0;
    if (n == 0) return;
    final int i = index.clamp(0, n - 1);
    if (simPlaying) {
      simPlaying = false;
      _playTimer?.cancel();
    }
    if (i == simHourIndex) {
      notifyListeners();
      return;
    }
    simHourIndex = i;
    notifyListeners();
    onSimulationOverlayChanged();
  }

  void toggleSimulationPlay() {
    final int n = simSeries?.hours.length ?? 0;
    if (n < 2) return;
    simPlaying = !simPlaying;
    _playTimer?.cancel();
    if (simPlaying) {
      _playTimer = Timer.periodic(resultPlayStep, (_) {
        if (isDisposed || !simShowingResult) {
          _playTimer?.cancel();
          return;
        }
        simHourIndex = (simHourIndex + 1) % n;
        notifyListeners();
        onSimulationOverlayChanged();
      });
    }
    notifyListeners();
  }

  void disposeSimulation() => _stopTimers();

  // ---------------------------------------------------------------------------

  bool _stale(int token) =>
      isDisposed || token != _runToken || simulation == null;

  void _poll(int token) {
    _pollTimer?.cancel();
    _pollTimer = Timer(pollInterval, () async {
      final SimulationSessionModel? current = simSession;
      if (_stale(token) || current == null) return;
      try {
        final SimulationSessionModel next =
            await service.getSimulationSession(current.id);
        if (_stale(token)) return;
        simSession = next;
        if (next.isCompleted) {
          await _loadResult(token, next);
          return;
        }
        if (next.isFailed) {
          _fail(next.errorMessage ?? LocaleKeys.mapSimFailed);
          return;
        }
        notifyListeners();
      } catch (_) {
        // Lỗi mạng thoáng qua: hỏi lại ở nhịp sau.
      }
      if (!_stale(token)) _poll(token);
    });
  }

  Future<void> _loadResult(int token, SimulationSessionModel session) async {
    final String region = simulation!.regionCode;
    try {
      final SimulationSeriesModel series =
          await service.getSimulationSeries(session.id, region);
      if (_stale(token)) return;
      if (series.hours.isEmpty) {
        _fail(LocaleKeys.mapSimNoResult);
        return;
      }
      simSeries = series;
      simHourIndex = 0;
      simPlaying = false;
      _phase = SimulationPhase.result;
      notifyListeners();
      onSimulationOverlayChanged();
    } catch (_) {
      if (_stale(token)) return;
      _fail(LocaleKeys.mapSimNoResult);
    }
  }

  void _fail(String message) {
    _pollTimer?.cancel();
    simError = message;
    _phase = SimulationPhase.failed;
    notifyListeners();
  }

  Future<void> _loadSpecs() async {
    if (_specsLoaded) return;
    try {
      final Map<String, SimulationParamSpec> specs =
          await service.getSimulationParams();
      if (isDisposed || specs.isEmpty) return;
      _specsLoaded = true;
      simSpecs = {...SimulationParamSpec.defaults, ...specs};
      notifyListeners();
    } catch (_) {
      // Giữ khoảng mặc định (khớp cấu hình backend).
    }
  }

  /// Báo sớm lý do không chạy được (banner + khoá "Bắt đầu") ngay khi vào
  /// chế độ sửa, không đợi tới lúc bấm.
  Future<void> _checkAvailability() async {
    final int token = _runToken;
    try {
      final SimulationAvailability a =
          await service.getSimulationAvailability();
      if (_stale(token) || a.available) return;
      simUnavailable = a.message;
      notifyListeners();
    } catch (_) {
      // Kiểm tra lại khi bấm "Bắt đầu".
    }
  }

  String _dioMessage(DioException e) {
    final Object? body = e.response?.data;
    final Object? msg = body is Map ? body['message'] : null;
    if (msg is String && msg.isNotEmpty) return msg;
    if (e.response?.statusCode == 403) return LocaleKeys.mapSimUnavailable;
    return LocaleKeys.mapSimError;
  }

  void _stopTimers() {
    _pollTimer?.cancel();
    _playTimer?.cancel();
    _pollTimer = null;
    _playTimer = null;
  }
}
