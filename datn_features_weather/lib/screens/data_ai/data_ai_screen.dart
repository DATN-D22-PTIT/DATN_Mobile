import 'package:datn_utilities/index.dart';
import 'package:flutter/material.dart';

import '../weather/widgets/weather_bottom_nav.dart';
import '../weather_map/model/province_boundary_model.dart';
import 'data_ai_service.dart';
import 'data_ai_widgets.dart';
import 'tabs/exports_tab.dart';
import 'tabs/ingestion_tab.dart';
import 'tabs/models_tab.dart';
import 'tabs/observations_tab.dart';
import 'tabs/sources_tab.dart';

class DataAiScreen extends StatefulWidget {
  const DataAiScreen({super.key});

  @override
  State<DataAiScreen> createState() => _DataAiScreenState();
}

class _DataAiScreenState extends State<DataAiScreen> {
  final DataAiService _service = DataAiService(DioClient.createDio());
  final ValueNotifier<int> _exportReload = ValueNotifier(0);
  final Set<int> _opened = {0};
  int _tab = 0;
  bool _isAdmin = false;
  bool? _canResearch; // null = đang kiểm tra quyền
  List<ProvinceModel> _provinces = [];

  List<String> get _tabs => [
        tr('Đầu vào', 'Input'),
        tr('Thực đo', 'Observed'),
        tr('Xuất file', 'Exports'),
        'Model AI',
        tr('Nguồn', 'Sources'),
      ];

  @override
  void initState() {
    super.initState();
    AccessRoles.current().then((roles) {
      if (!mounted) return;
      setState(() {
        _isAdmin = AccessRoles.isAdmin(roles);
        _canResearch = AccessRoles.canResearch(roles);
      });
      if (_canResearch == true) _loadProvinces();
    });
  }

  @override
  void dispose() {
    _exportReload.dispose();
    _service.dispose();
    super.dispose();
  }

  Future<void> _loadProvinces() async {
    try {
      final Response<Map<String, dynamic>> res = await DioClient.createDio()
          .get<Map<String, dynamic>>(UrlDatn.mapProvinceBoundaries);
      final ProvinceBoundariesModel model =
          ProvinceBoundariesModel.fromJson(res.data ?? {});
      final List<ProvinceModel> list = model.byCode.values.toList()
        ..sort((a, b) => a.name.compareTo(b.name));
      if (mounted) setState(() => _provinces = list);
    } catch (_) {
    }
  }

  void _select(int index) {
    if (_tab == index) return;
    setState(() {
      _tab = index;
      _opened.add(index);
    });
  }

  void _showExports() {
    _exportReload.value++;
    _select(2);
  }

  Widget _body(int index) {
    if (!_opened.contains(index)) return const SizedBox.shrink();
    return switch (index) {
      0 => IngestionTab(service: _service, onExportCreated: _showExports),
      1 => ObservationsTab(
          service: _service,
          provinces: _provinces,
          onExportCreated: _showExports),
      2 => ExportsTab(
          service: _service,
          provinces: _provinces,
          isAdmin: _isAdmin,
          reloadSignal: _exportReload),
      3 => ModelsTab(service: _service, isAdmin: _isAdmin),
      _ => SourcesTab(service: _service, isAdmin: _isAdmin),
    };
  }

  @override
  Widget build(BuildContext context) {
    PersonalPreferences.watch(context);
    return Scaffold(
      backgroundColor: ColorApp.accountBackground,
      bottomNavigationBar:
          const WeatherBottomNav(activeIndex: WeatherBottomNav.dataIndex),
      body: Column(children: [
          AppScreenHeader(
              title: tr('Dữ liệu & AI', 'Data & AI'),
              subtitle: _isAdmin
                  ? tr('Tra cứu và quản lý dữ liệu khí tượng',
                      'Explore and manage weather data')
                  : tr('Tra cứu dữ liệu khí tượng (chỉ xem)',
                      'Explore weather data (read-only)')),
          const SizedBox(height: 16),
          if (_canResearch == true)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: panel(Padding(
                padding: const EdgeInsets.all(4),
                child: Row(children: [
                  for (int i = 0; i < _tabs.length; i++)
                    Expanded(
                        child: Semantics(
                      selected: _tab == i,
                      child: InkWell(
                        borderRadius: BorderRadius.circular(11),
                        onTap: () => _select(i),
                        child: Container(
                          constraints: const BoxConstraints(minHeight: 44),
                          alignment: Alignment.center,
                          padding: const EdgeInsets.symmetric(
                              horizontal: 2, vertical: 10),
                          decoration: BoxDecoration(
                              color: _tab == i
                                  ? ColorApp.accountIconTealBg
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(11)),
                          child: Text(_tabs[i],
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: _tab == i
                                      ? FontWeight.w700
                                      : FontWeight.w500,
                                  color: _tab == i
                                      ? ColorApp.accountAccent
                                      : ColorApp.navInactive)),
                        ),
                      ),
                    )),
                ]),
              )),
            ),
          const SizedBox(height: 4),
          Expanded(
              child: switch (_canResearch) {
            null => const Center(child: CircularProgressIndicator()),
            false => EmptyMessage(Icons.lock_outline_rounded,
                tr('Chưa có quyền truy cập', 'No access'),
                subtitle: tr(
                    'Dữ liệu & AI dành cho Nhà nghiên cứu và Quản trị viên.',
                    'Data & AI is available to researchers and administrators.')),
            true => IndexedStack(index: _tab, children: [
                for (int i = 0; i < 5; i++) _body(i),
              ]),
          }),
      ]),
    );
  }
}
