import 'widgets/account_select_field.dart';
import 'package:datn_utilities/index.dart';
import 'package:flutter/material.dart';

class AccountPreferencesScreen extends StatelessWidget {
  const AccountPreferencesScreen({super.key});
  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: PersonalPreferences.instance,
        builder: (context, _) {
          final prefs = PersonalPreferences.instance;
          Future<void> save(
              {String? temperature, String? wind, String? locale}) async {
            try {
              await prefs.update(
                  temperature: temperature, wind: wind, locale: locale);
            } catch (_) {
              if (context.mounted)
                ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(LocaleKeys.commonError)));
            }
          }

          return Scaffold(
            backgroundColor: ColorApp.accountBackground,
            body: Column(children: [
              AppScreenHeader(
                  title: prefs.text('Tùy chọn cá nhân', 'Personal preferences'),
                  onBack: () => Navigator.of(context).maybePop()),
              Expanded(
                  child: ListView(padding: const EdgeInsets.all(20), children: [
              Text(prefs.text('Tự động lưu theo tài khoản trên thiết bị này.',
                  'Automatically saved for your account on this device.')),
              const SizedBox(height: 20),
              AccountSelectField(
                  value: prefs.tempUnit,
                  label: prefs.text('Đơn vị nhiệt độ', 'Temperature unit'),
                  items: ['C', 'F']
                      .map(
                          (v) => DropdownMenuItem(value: v, child: Text('°$v')))
                      .toList(),
                  onChanged: (v) => save(temperature: v)),
              const SizedBox(height: 20),
              AccountSelectField(
                  value: prefs.windUnit,
                  label: prefs.text('Đơn vị gió', 'Wind speed unit'),
                  items: ['kmh', 'ms']
                      .map((v) => DropdownMenuItem(
                          value: v, child: Text(v == 'ms' ? 'm/s' : 'km/h')))
                      .toList(),
                  onChanged: (v) => save(wind: v)),
              const SizedBox(height: 20),
              AccountSelectField(
                  value: prefs.language,
                  label: prefs.text('Ngôn ngữ', 'Language'),
                  items: const [
                    DropdownMenuItem(value: 'vi', child: Text('Tiếng Việt')),
                    DropdownMenuItem(value: 'en', child: Text('English'))
                  ],
                  onChanged: (v) => save(locale: v)),
            ])),
            ]),
          );
        },
      );
}
