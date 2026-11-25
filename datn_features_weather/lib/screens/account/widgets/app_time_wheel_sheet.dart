import 'package:datn_utilities/index.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

Future<TimeOfDay?> showAppTimeWheelSheet(
  BuildContext context, {
  TimeOfDay initial = const TimeOfDay(hour: 9, minute: 0),
}) {
  return showModalBottomSheet<TimeOfDay>(
    context: context,
    backgroundColor: ColorApp.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
    ),
    useSafeArea: true,
    builder: (_) => _AppTimeWheelSheet(initial: initial),
  );
}

class _AppTimeWheelSheet extends StatefulWidget {
  const _AppTimeWheelSheet({required this.initial});

  final TimeOfDay initial;

  @override
  State<_AppTimeWheelSheet> createState() => _AppTimeWheelSheetState();
}

class _AppTimeWheelSheetState extends State<_AppTimeWheelSheet> {
  late TimeOfDay _time = widget.initial;

  String tr(String vi, String en) => PersonalPreferences.instance.text(vi, en);

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(8, 10, 8, 6),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              CupertinoButton(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                onPressed: () => Navigator.of(context).pop(),
                child: Text(
                  tr('Hủy', 'Cancel'),
                  style: const TextStyle(
                      fontSize: 17, color: ColorApp.accountTextMuted),
                ),
              ),
              Text(
                tr('Chọn giờ', 'Select time'),
                style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w600,
                    color: ColorApp.accountTextStrong),
              ),
              CupertinoButton(
                key: const Key('time_wheel_confirm'),
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                onPressed: () => Navigator.of(context).pop(_time),
                child: Text(
                  tr('Xong', 'Done'),
                  style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w600,
                      color: ColorApp.accountAccent),
                ),
              ),
            ],
          ),
        ),
        const Divider(height: 1, thickness: 0.5, color: ColorApp.accountBorder),
        SizedBox(
          height: 216,
          child: Localizations(
            locale: const Locale('en'),
            delegates: const [
              DefaultWidgetsLocalizations.delegate,
              DefaultCupertinoLocalizations.delegate,
            ],
            child: CupertinoTheme(
              data: const CupertinoThemeData(
                brightness: Brightness.light,
                textTheme: CupertinoTextThemeData(
                  dateTimePickerTextStyle: TextStyle(
                      fontSize: 21, color: ColorApp.accountTextStrong),
                ),
              ),
              child: CupertinoDatePicker(
                key: const Key('time_wheel_picker'),
                mode: CupertinoDatePickerMode.time,
                use24hFormat: true,
                initialDateTime: DateTime(
                    2000, 1, 1, widget.initial.hour, widget.initial.minute),
                onDateTimeChanged: (value) =>
                    setState(() => _time = TimeOfDay.fromDateTime(value)),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
