import 'package:datn_utilities/index.dart';
import 'package:flutter/material.dart';

import '../model/map_weather_model.dart';

/// Thanh thời gian 12 giờ ở đáy bản đồ (khi chưa chọn nơi nào): nút phát / tạm
/// dừng, tên lớp, trạng thái, ô giờ đang xem và thanh trượt 12 mốc.
class MapTimelineBar extends StatelessWidget {
  final String layerLabel;
  final List<DateTime> times;
  final int index;

  /// Vị trí có phần lẻ khi đang phát (núm trượt chạy liền).
  final double position;
  final bool playing;
  final VoidCallback onTogglePlay;
  final ValueChanged<int> onSeek;

  const MapTimelineBar({
    super.key,
    required this.layerLabel,
    required this.times,
    required this.index,
    required this.position,
    required this.playing,
    required this.onTogglePlay,
    required this.onSeek,
  });

  @override
  Widget build(BuildContext context) {
    PersonalPreferences.watch(context);
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 8),
      decoration: BoxDecoration(
        color: ColorApp.mapButton,
        borderRadius: BorderRadius.circular(22),
        boxShadow: const [
          BoxShadow(
              color: ColorApp.mapShadow, blurRadius: 18, offset: Offset(0, 6)),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              _PlayButton(playing: playing, size: 44, onTap: onTogglePlay),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '$layerLabel · ${LocaleKeys.mapTimelineTitle}',
                      style: OneUiText.mapTimelineTitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 3),
                    Text(_status(), style: OneUiText.mapTimelineSub),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              _TimePill(label: timelineLabel(times, index)),
            ],
          ),
          const SizedBox(height: 10),
          MapTimelineSlider(
            times: times,
            index: index,
            position: position,
            playing: playing,
            onSeek: onSeek,
            tickLabels: const [0, 3, 6, 9, 11],
          ),
        ],
      ),
    );
  }

  String _status() {
    if (!playing && index == 0) return LocaleKeys.mapTimelineHint;
    final String state =
        playing ? LocaleKeys.mapTimelinePlaying : LocaleKeys.mapTimelinePaused;
    return '$state · ${dayLabel(times[index])}';
  }
}

/// Thanh thời gian thu gọn trong bảng chi tiết (khi đang chọn tỉnh / xã).
class MapTimelineCompact extends StatelessWidget {
  final List<DateTime> times;
  final int index;

  /// Vị trí có phần lẻ khi đang phát (núm trượt chạy liền).
  final double position;
  final bool playing;
  final VoidCallback onTogglePlay;
  final ValueChanged<int> onSeek;

  const MapTimelineCompact({
    super.key,
    required this.times,
    required this.index,
    required this.position,
    required this.playing,
    required this.onTogglePlay,
    required this.onSeek,
  });

  @override
  Widget build(BuildContext context) {
    PersonalPreferences.watch(context);
    return Container(
      padding: const EdgeInsets.fromLTRB(8, 8, 8, 4),
      decoration: BoxDecoration(
        color: ColorApp.mapTimelineCompactBg,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          _PlayButton(playing: playing, size: 34, onTap: onTogglePlay),
          const SizedBox(width: 10),
          Expanded(
            child: MapTimelineSlider(
              times: times,
              index: index,
              position: position,
              playing: playing,
              onSeek: onSeek,
              tickLabels: [0, times.length - 1],
              compact: true,
            ),
          ),
          const SizedBox(width: 10),
          _TimePill(label: timelineLabel(times, index)),
        ],
      ),
    );
  }
}

/// Thanh trượt các mốc giờ: bấm hoặc kéo để chọn giờ; nhãn dưới các mốc
/// [tickLabels].
class MapTimelineSlider extends StatelessWidget {
  final List<DateTime> times;
  final int index;
  final double position;
  final ValueChanged<int> onSeek;
  final List<int> tickLabels;
  final bool compact;

  /// Đang phát: núm và vạch tiến trượt đều giữa các nhịp.
  final bool playing;

  const MapTimelineSlider({
    super.key,
    required this.times,
    required this.index,
    required this.position,
    required this.onSeek,
    required this.tickLabels,
    this.compact = false,
    this.playing = false,
  });

  static const double _hPad = 9;

  @override
  Widget build(BuildContext context) {
    PersonalPreferences.watch(context);
    final double knob = compact ? 16 : 18;
    final Duration move = playing ? mapPlayTick : Duration.zero;
    return LayoutBuilder(
      builder: (context, box) {
        final double width = box.maxWidth - _hPad * 2;
        final int last = times.length - 1;
        final double step = last > 0 ? width / last : 0;
        double xOf(int i) => _hPad + step * i;
        void seekAt(double dx) {
          if (last <= 0) return;
          final int i = ((dx - _hPad) / step).round().clamp(0, last);
          if (i != index) onSeek(i);
        }

        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapDown: (d) => seekAt(d.localPosition.dx),
          onHorizontalDragUpdate: (d) => seekAt(d.localPosition.dx),
          child: SizedBox(
            height: compact ? 38 : 40,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Positioned(
                  left: _hPad,
                  right: _hPad,
                  top: 9,
                  child: Container(
                    height: 4,
                    decoration: BoxDecoration(
                      color: ColorApp.mapTimelineTrack,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                AnimatedPositioned(
                  duration: move,
                  left: _hPad,
                  top: 9,
                  width: step * position,
                  child: Container(
                    height: 4,
                    decoration: BoxDecoration(
                      color: ColorApp.mapAccent,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                for (int i = 0; i <= last; i++)
                  Positioned(
                    left: xOf(i) - 1.5,
                    top: 9.5,
                    child: Container(
                      width: 3,
                      height: 3,
                      decoration: BoxDecoration(
                        color: i <= position
                            ? ColorApp.mapAccent
                            : ColorApp.mapTimelineTick,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                for (final int i in tickLabels)
                  if (i >= 0 && i <= last) _buildLabel(i, xOf(i), box.maxWidth),
                AnimatedPositioned(
                  duration: move,
                  left: _hPad + step * position - knob / 2,
                  top: 11 - knob / 2,
                  child: Container(
                    width: knob,
                    height: knob,
                    decoration: BoxDecoration(
                      color: ColorApp.white,
                      shape: BoxShape.circle,
                      border: Border.all(color: ColorApp.mapAccent, width: 3),
                      boxShadow: const [
                        BoxShadow(
                            color: ColorApp.mapShadow,
                            blurRadius: 6,
                            offset: Offset(0, 2)),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildLabel(int i, double x, double maxWidth) {
    const double w = 48;
    final double left = (x - w / 2).clamp(-4, maxWidth - w + 4);
    final TextAlign align = i == 0
        ? TextAlign.left
        : (i == times.length - 1 ? TextAlign.right : TextAlign.center);
    return Positioned(
      left: i == 0 ? 0 : (i == times.length - 1 ? maxWidth - w : left),
      top: 20,
      width: w,
      child: Text(
        i == 0
            ? LocaleKeys.mapTimelineNow
            : formatHour(times[i]).replaceFirst(RegExp(r'^0'), ''),
        style: OneUiText.mapTimelineTick,
        textAlign: align,
      ),
    );
  }
}

class _PlayButton extends StatelessWidget {
  final bool playing;
  final double size;
  final VoidCallback onTap;

  const _PlayButton(
      {required this.playing, required this.size, required this.onTap});

  @override
  Widget build(BuildContext context) {
    PersonalPreferences.watch(context);
    return Semantics(
      button: true,
      label: playing ? LocaleKeys.mapTimelinePause : LocaleKeys.mapTimelinePlay,
      child: Material(
        color: ColorApp.mapAccent,
        shape: const CircleBorder(),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: SizedBox(
            width: size,
            height: size,
            child: Icon(
              playing ? Icons.pause_rounded : Icons.play_arrow_rounded,
              size: size * 0.55,
              color: ColorApp.white,
            ),
          ),
        ),
      ),
    );
  }
}

class _TimePill extends StatelessWidget {
  final String label;

  const _TimePill({required this.label});

  @override
  Widget build(BuildContext context) {
    PersonalPreferences.watch(context);
    return Container(
      constraints: const BoxConstraints(minWidth: 60),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: ColorApp.mapTimelinePill,
        borderRadius: BorderRadius.circular(9999),
      ),
      child: Text(label,
          style: OneUiText.mapTimelinePill, textAlign: TextAlign.center),
    );
  }
}

/// Nhãn giờ đang xem: "Bây giờ" ở mốc 0, còn lại "17:00".
String timelineLabel(List<DateTime> times, int index) =>
    index == 0 ? LocaleKeys.mapTimelineNow : formatHour(times[index]);

/// "Hôm nay" / "Ngày mai" theo ngày của giờ đang xem.
String dayLabel(DateTime t) {
  final DateTime now = DateTime.now();
  final bool today =
      t.year == now.year && t.month == now.month && t.day == now.day;
  return today ? LocaleKeys.mapTimelineToday : LocaleKeys.mapTimelineTomorrow;
}
