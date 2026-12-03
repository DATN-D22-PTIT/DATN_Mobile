import 'package:datn_utilities/index.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../model/map_simulation_model.dart';
import 'map_action_button.dart';

/// Mở khung nhập mức thay đổi của một thông số (Figma "Chạm ô Nhiệt độ – nhập
/// số + gợi ý cộng / trừ nhanh"). Trả về mức mới ("Về gốc" = 0), null khi đóng.
Future<double?> showMapSimulationEditor(
  BuildContext context, {
  required String placeName,
  required SimulationParam param,
  required SimulationParamSpec spec,
  required double? base,
  required double adjust,
}) {
  return showModalBottomSheet<double>(
    context: context,
    isScrollControlled: true,
    backgroundColor: ColorApp.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
    ),
    builder: (_) => MapSimulationEditorSheet(
      placeName: placeName,
      param: param,
      spec: spec,
      base: base,
      adjust: adjust,
    ),
  );
}

class MapSimulationEditorSheet extends StatefulWidget {
  final String placeName;
  final SimulationParam param;
  final SimulationParamSpec spec;
  final double? base;
  final double adjust;

  const MapSimulationEditorSheet({
    super.key,
    required this.placeName,
    required this.param,
    required this.spec,
    required this.base,
    required this.adjust,
  });

  @override
  State<MapSimulationEditorSheet> createState() =>
      _MapSimulationEditorSheetState();
}

class _MapSimulationEditorSheetState extends State<MapSimulationEditorSheet> {
  late final TextEditingController _controller = _initController();

  /// Mức hợp lệ đang nhập; null = trống / sai / ngoài khoảng.
  late double? _value = _parse(_controller.text);

  SimulationParamSpec get _spec => widget.spec;

  TextEditingController _initController() {
    final String text = _spec.format(widget.adjust);
    return TextEditingController(text: text)
      ..selection = TextSelection(baseOffset: 0, extentOffset: text.length);
  }

  double? _parse(String text) {
    final double? v = double.tryParse(text.trim().replaceAll(',', '.'));
    return v != null && _spec.contains(v) ? v : null;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onChanged(String text) {
    final double? next = _parse(text);
    if (next != _value) setState(() => _value = next);
  }

  /// Gợi ý ±: cộng vào số đang nhập (trống / sai thì tính từ 0), kẹp khoảng.
  void _applyStep(double step) {
    final double next = _spec.snap((_value ?? 0) + step);
    final String text = _spec.format(next);
    _controller.value = TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
    setState(() => _value = next);
  }

  void _submit() {
    final double? v = _value;
    if (v != null) Navigator.of(context).pop(_spec.snap(v));
  }

  @override
  Widget build(BuildContext context) {
    PersonalPreferences.watch(context);
    final double bottom = MediaQuery.viewInsetsOf(context).bottom +
        MediaQuery.paddingOf(context).bottom;
    return Padding(
      padding: EdgeInsets.fromLTRB(20, 12, 20, 16 + bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: const BoxDecoration(
                color: ColorApp.mapDivider,
                borderRadius: BorderRadius.all(Radius.circular(2)),
              ),
            ),
          ),
          const SizedBox(height: 8),
          _buildHeader(),
          const SizedBox(height: 18),
          Text(LocaleKeys.mapSimulationAdjustTitle(_spec.unit),
              style: OneUiText.mapTimelineTick),
          const SizedBox(height: 6),
          _buildInput(),
          const SizedBox(height: 10),
          Center(child: _buildStatus()),
          const SizedBox(height: 16),
          _buildQuickSteps(),
          const SizedBox(height: 20),
          _buildActions(),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(widget.param.label, style: OneUiText.mapSheetTitle),
              const SizedBox(height: 2),
              Text(
                LocaleKeys.mapSimulationBaseLine(
                    widget.placeName, widget.param.formatValue(widget.base)),
                style: OneUiText.mapTimelineSub,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
        InkWell(
          onTap: () => Navigator.of(context).pop(),
          customBorder: const CircleBorder(),
          child: const Padding(
            padding: EdgeInsets.all(4),
            child: Icon(Icons.close, size: 18, color: ColorApp.mapTextMuted),
          ),
        ),
      ],
    );
  }

  Widget _buildInput() {
    const OutlineInputBorder border = OutlineInputBorder(
      borderRadius: BorderRadius.all(Radius.circular(16)),
      borderSide: BorderSide(color: ColorApp.mapDivider),
    );
    final bool negative = _spec.min < 0;
    final String decimals = _spec.decimals > 0 ? r'[.,]?\d{0,1}' : '';
    return TextField(
      controller: _controller,
      autofocus: true,
      textAlign: TextAlign.center,
      style: OneUiText.mapSimValue,
      keyboardType: TextInputType.numberWithOptions(
          decimal: _spec.decimals > 0, signed: negative),
      textInputAction: TextInputAction.done,
      inputFormatters: [
        FilteringTextInputFormatter.allow(
            RegExp('^${negative ? '-?' : ''}\\d*$decimals')),
      ],
      onChanged: _onChanged,
      onSubmitted: (_) => _submit(),
      decoration: InputDecoration(
        isDense: true,
        filled: true,
        fillColor: ColorApp.mapTile,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        suffixText: _spec.unit,
        suffixStyle: OneUiText.mapSimUnit,
        border: border,
        enabledBorder: border,
        focusedBorder: border.copyWith(
          borderSide: const BorderSide(color: ColorApp.mapAccent, width: 1.5),
        ),
      ),
    );
  }

  Widget _buildStatus() {
    final double? v = _value;
    if (v == null) {
      return Text(
        LocaleKeys.mapSimulationRange(
            _spec.formatAdjust(_spec.min), _spec.formatAdjust(_spec.max)),
        style: OneUiText.mapSimError,
        textAlign: TextAlign.center,
      );
    }
    final double? result = widget.param.applied(widget.base, _spec, v);
    final bool changed = v.abs() >= 1e-9;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: changed ? ColorApp.mapSimEditedBg : Colors.transparent,
        borderRadius: const BorderRadius.all(Radius.circular(12)),
      ),
      child: Text(
        LocaleKeys.mapSimulationResult(widget.param.formatValue(result)),
        style: OneUiText.mapSimDelta,
      ),
    );
  }

  Widget _buildQuickSteps() {
    final List<double> steps = _spec.quickSteps;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('${LocaleKeys.mapSimulationSuggest} (${_spec.unit})',
            style: OneUiText.mapTimelineTick),
        const SizedBox(height: 6),
        Row(
          children: [
            for (int i = 0; i < steps.length; i++) ...[
              if (i > 0) const SizedBox(width: 6),
              Expanded(
                child: OutlinedButton(
                  onPressed: () => _applyStep(steps[i]),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size.fromHeight(34),
                    padding: EdgeInsets.zero,
                    side: const BorderSide(color: ColorApp.mapDivider),
                    shape: const StadiumBorder(),
                  ),
                  child: FittedBox(
                    child: Text(
                        '${steps[i] > 0 ? '+' : ''}${_spec.format(steps[i])}',
                        style: OneUiText.mapSimQuick),
                  ),
                ),
              ),
            ],
          ],
        ),
      ],
    );
  }

  Widget _buildActions() {
    return Row(
      children: [
        SizedBox(
          width: 120,
          child: MapActionButton(
            label: LocaleKeys.mapSimulationRestore,
            primary: false,
            onTap: () => Navigator.of(context).pop(0.0),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: MapActionButton(
            label: LocaleKeys.mapSimulationDone,
            onTap: _value == null ? null : _submit,
          ),
        ),
      ],
    );
  }
}
