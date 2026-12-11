import 'package:datn_utilities/index.dart';
import 'package:flutter/material.dart';

import '../../weather_map/model/map_simulation_model.dart';
import '../model/chat_model.dart';

class ChatPendingActionCard extends StatelessWidget {
  final ChatPendingActionModel action;
  final bool busy;
  final VoidCallback onConfirm;
  final VoidCallback onCancel;

  const ChatPendingActionCard({
    super.key,
    required this.action,
    required this.busy,
    required this.onConfirm,
    required this.onCancel,
  });

  /// "precipitation: 50.0" -> "Lượng mưa +50%" (nhãn + đơn vị như bảng mô phỏng).
  static String _paramText(MapEntry<String, dynamic> e) {
    final num? v = e.value is num ? e.value as num : num.tryParse('${e.value}');
    final SimulationParam? param = SimulationParam.values
        .where((p) => p.key == e.key)
        .firstOrNull;
    if (v == null || param == null) return '${e.key}: ${e.value}';
    final String unit = SimulationParamSpec.defaults[e.key]?.unit ?? '';
    final String number =
        v == v.roundToDouble() ? v.round().toString() : v.toString();
    final String sign = v > 0 ? '+' : '';
    final String space = unit == '%' || unit.startsWith('°') ? '' : ' ';
    return '${param.label} $sign$number$space$unit';
  }

  @override
  Widget build(BuildContext context) {
    PersonalPreferences.watch(context);
    final String region = action.regionName ?? action.regionCode ?? '-';
    final String params =
        action.modifications.entries.map(_paramText).join(', ');
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: ColorApp.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: ColorApp.accountBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(action.scenarioName,
                    style: OneUiText.accountMenuTitle),
              ),
              const SizedBox(width: 8),
              _StatusBadge(status: action.status),
            ],
          ),
          const SizedBox(height: 8),
          _Line(LocaleKeys.chatActionRegion, region),
          if (action.horizonHours != null)
            _Line(LocaleKeys.chatActionHorizon, '${action.horizonHours}h'),
          if (params.isNotEmpty) _Line(LocaleKeys.chatActionParams, params),
          if (action.isPending) ...[
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _ActionButton(
                    label: LocaleKeys.chatActionConfirm,
                    filled: true,
                    busy: busy,
                    onTap: busy ? null : onConfirm,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _ActionButton(
                    label: LocaleKeys.chatActionCancel,
                    filled: false,
                    busy: false,
                    onTap: busy ? null : onCancel,
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _Line extends StatelessWidget {
  final String label;
  final String value;

  const _Line(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 2),
      child: Text('$label: $value', style: OneUiText.accountMenuSubtitle),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  final String status;

  const _StatusBadge({required this.status});

  @override
  Widget build(BuildContext context) {
    final (String label, Color color, Color background) = switch (status) {
      'PENDING' => (
          LocaleKeys.chatStatusPending,
          ColorApp.accountIconAmber,
          ColorApp.accountIconAmberBg
        ),
      'CONFIRMED' => (
          LocaleKeys.chatStatusConfirmed,
          ColorApp.accountAccent,
          ColorApp.accountPopupIconBg
        ),
      'FAILED' => (
          LocaleKeys.chatStatusFailed,
          ColorApp.accountIconRed,
          ColorApp.accountIconRedBg
        ),
      'CANCELLED' => (
          LocaleKeys.chatStatusCancelled,
          ColorApp.accountTextMuted,
          ColorApp.accountCloseBg
        ),
      _ => (status, ColorApp.accountTextMuted, ColorApp.accountCloseBg),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: OneUiText.accountMenuSubtitle.copyWith(color: color),
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  final String label;
  final bool filled;
  final bool busy;
  final VoidCallback? onTap;

  const _ActionButton({
    required this.label,
    required this.filled,
    required this.busy,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: filled ? ColorApp.accountAccent : ColorApp.white,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: onTap,
        child: Container(
          height: 38,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            border: filled ? null : Border.all(color: ColorApp.accountBorder),
          ),
          child: busy
              ? const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(
                      strokeWidth: 2, color: ColorApp.white),
                )
              : Text(
                  label,
                  style: filled
                      ? OneUiText.chatBubbleUser
                      : OneUiText.accountTextButton,
                ),
        ),
      ),
    );
  }
}
