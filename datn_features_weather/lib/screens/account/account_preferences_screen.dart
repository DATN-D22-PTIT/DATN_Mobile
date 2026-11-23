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
            appBar: AppBar(
                title: Text(
                    prefs.text('Tùy chọn cá nhân', 'Personal preferences')),
                backgroundColor: ColorApp.accountAccent),
            body: ListView(padding: const EdgeInsets.all(20), children: [
              Text(prefs.text('Tự động lưu theo tài khoản trên thiết bị này.',
                  'Automatically saved for your account on this device.')),
              const SizedBox(height: 20),
              DropdownButtonFormField<String>(
                  value: prefs.tempUnit,
                  decoration: InputDecoration(
                      labelText:
                          prefs.text('Đơn vị nhiệt độ', 'Temperature unit')),
                  items: ['C', 'F']
                      .map(
                          (v) => DropdownMenuItem(value: v, child: Text('°$v')))
                      .toList(),
                  onChanged: (v) => save(temperature: v)),
              const SizedBox(height: 20),
              DropdownButtonFormField<String>(
                  value: prefs.windUnit,
                  decoration: InputDecoration(
                      labelText: prefs.text('Đơn vị gió', 'Wind speed unit')),
                  items: ['kmh', 'ms']
                      .map((v) => DropdownMenuItem(
                          value: v, child: Text(v == 'ms' ? 'm/s' : 'km/h')))
                      .toList(),
                  onChanged: (v) => save(wind: v)),
              const SizedBox(height: 20),
              DropdownButtonFormField<String>(
                  value: prefs.language,
                  decoration: InputDecoration(
                      labelText: prefs.text('Ngôn ngữ', 'Language')),
                  items: const [
                    DropdownMenuItem(value: 'vi', child: Text('Tiếng Việt')),
                    DropdownMenuItem(value: 'en', child: Text('English'))
                  ],
                  onChanged: (v) => save(locale: v)),
            ]),
          );
        },
      );
}
