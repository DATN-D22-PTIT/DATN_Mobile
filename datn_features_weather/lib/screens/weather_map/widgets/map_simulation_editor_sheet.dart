import 'package:datn_utilities/index.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../model/map_simulation_model.dart';
import 'map_action_button.dart';

/// Mở khung nhập một thông số mô phỏng; trả về giá trị mới (bấm "Về gốc" = [base]),
/// null khi đóng mà không chọn.
Future<double?> showMapSimulationEditor(
  BuildContext context, {
  required String placeName,
  required SimulationParam param,
  required double base,
  required double value,
}) {
  return showModalBottomSheet<double>(
    context: context,
    isScrollControlled: true,
    backgroundColor: ColorApp.white,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
    ),
    builder: (_) => MapSimulationEditorSheet(
      placeName: placeName,
      param: param,
      base: base,
      value: value,
    ),
  );
}

class MapSimulationEditorSheet extends StatefulWidget {
  final String placeName;
  final SimulationParam param;
  final double base;
  final double value;

  const MapSimulationEditorSheet({
    super.key,
    required this.placeName,
    required this.param,
    required this.base,
    required this.value,
  });

  @override
  State<MapSimulationEditorSheet> createState() =>
      _MapSimulationEditorSheetState();
}

class _MapSimulationEditorSheetState extends State<MapSimulationEditorSheet> {
  late final TextEditingController _controller = _initController();

  /// Giá trị hợp lệ đang nhập, null = trống / ngoài khoảng.
  late double? _value = _p.parse(_controller.text);

  SimulationParam get _p => widget.param;

  TextEditingController _initController() {
    final String text = _p.formatInput(widget.value);
    return TextEditingController(text: text)
      ..selection = TextSelection(baseOffset: 0, extentOffset: text.length);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onChanged(String text) {
    final double? next = _p.parse(text);
    if (next != _value) setState(() => _value = next);
  }

  /// Bấm gợi ý ±: cộng vào số đang nhập (trống / sai thì tính từ gốc).
  void _applyDelta(double delta) {
    final double next = _p.shift(_value ?? widget.base, delta);
    final String text = _p.formatInput(next);
    _controller.value = TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
    setState(() => _value = next);
  }

  void _submit() {
    final double? v = _value;
    if (v != null) Navigator.of(context).pop(v);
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
              decoration: BoxDecoration(
                color: ColorApp.mapDivider,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          SizedBox(height: 8),
          _buildHeader(),
          SizedBox(height: 20),
          _buildInput(),
          SizedBox(height: 10),
          Center(child: _buildStatus()),
          SizedBox(height: 16),
          _buildSuggestions(),
          SizedBox(height: 20),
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
              Text(_p.label, style: OneUiText.mapSheetTitle),
              SizedBox(height: 2),
              Text(
                '${widget.placeName} · ${LocaleKeys.mapSimulationBaseTitle} '
                '${_p.withUnit(widget.base)}',
                style: OneUiText.mapTimelineSub,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
        InkWell(
          onTap: () => Navigator.of(context).pop(),
          customBorder: CircleBorder(),
          child: Padding(
            padding: EdgeInsets.all(4),
            child: Icon(Icons.close, size: 18, color: ColorApp.mapTextMuted),
          ),
        ),
      ],
    );
  }

  Widget _buildInput() {
    final OutlineInputBorder border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(16),
      borderSide: BorderSide(color: ColorApp.mapDivider),
    );
    return TextField(
      controller: _controller,
      autofocus: true,
      textAlign: TextAlign.center,
      style: OneUiText.mapSimValue,
      keyboardType: TextInputType.numberWithOptions(
          decimal: true, signed: _p.allowsNegative),
      textInputAction: TextInputAction.done,
      inputFormatters: [
        // Tối đa 2 chữ số lẻ (0,01); chỉ nhiệt độ được nhập số âm.
        FilteringTextInputFormatter.allow(
          _p.allowsNegative
              ? RegExp(r'^-?\d*[.,]?\d{0,2}')
              : RegExp(r'^\d*[.,]?\d{0,2}'),
        ),
      ],
      onChanged: _onChanged,
      onSubmitted: (_) => _submit(),
      decoration: InputDecoration(
        isDense: true,
        filled: true,
        fillColor: ColorApp.mapTile,
        contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        suffixText: _p.unit,
        suffixStyle: OneUiText.mapSimUnit,
        border: border,
        enabledBorder: border,
        focusedBorder: border.copyWith(
          borderSide: BorderSide(color: ColorApp.mapAccent, width: 1.5),
        ),
      ),
    );
  }

  Widget _buildStatus() {
    final double? v = _value;
    if (v == null) {
      return Text(
        '${LocaleKeys.mapSimulationRangeFrom} ${_p.formatInput(_p.min)} '
        '${LocaleKeys.mapSimulationRangeTo} ${_p.withUnit(_p.max)}',
        style: OneUiText.mapSimError,
      );
    }
    final double delta = v - widget.base;
    final bool changed = delta.abs() >= SimulationParam.precision / 2;
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: changed ? ColorApp.mapSimEditedBg : Colors.transparent,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        changed
            ? '${_p.formatDelta(delta)} ${LocaleKeys.mapSimulationVsBase}'
            : LocaleKeys.mapSimulationBaseTitle,
        style: OneUiText.mapSimDelta,
      ),
    );
  }

  Widget _buildSuggestions() {
    final List<double> deltas = _p.suggestedDeltas;
    final String unit = _p.unit.isEmpty ? '' : ' (${_p.unit})';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('${LocaleKeys.mapSimulationSuggest}$unit',
            style: OneUiText.mapTimelineTick),
        SizedBox(height: 6),
        Row(
          children: [
            for (int i = 0; i < deltas.length; i++) ...[
              if (i > 0) SizedBox(width: 6),
              Expanded(
                child: OutlinedButton(
                  onPressed: () => _applyDelta(deltas[i]),
                  style: OutlinedButton.styleFrom(
                    minimumSize: Size.fromHeight(34),
                    padding: EdgeInsets.zero,
                    side: BorderSide(color: ColorApp.mapDivider),
                    shape: StadiumBorder(),
                  ),
                  child: Text(_p.formatStep(deltas[i]),
                      style: OneUiText.mapSimQuick),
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
            onTap: () => Navigator.of(context).pop(widget.base),
          ),
        ),
        SizedBox(width: 12),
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
