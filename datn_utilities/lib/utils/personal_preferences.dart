import 'dart:convert';
import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Local preferences are isolated by the authenticated JWT subject.
class PersonalPreferences extends ChangeNotifier {
  PersonalPreferences._();
  static void watch(BuildContext context) {
    context.dependOnInheritedWidgetOfExactType<PreferencesScope>();
  }

  static final instance = PersonalPreferences._();
  String? _user;
  String tempUnit = 'C';
  String windUnit = 'kmh';
  String language = 'vi';
  bool get english => language == 'en';
  String text(String vi, String en) => english ? en : vi;
  double temperature(num c) => tempUnit == 'F' ? c * 9 / 5 + 32 : c.toDouble();
  String get temperatureUnit => '°$tempUnit';
  String get windLabel => windUnit == 'ms' ? 'm/s' : 'km/h';
  double windFromMs(num ms) => windUnit == 'ms' ? ms.toDouble() : ms * 3.6;
  double windFromKmh(num kmh) => windUnit == 'ms' ? kmh / 3.6 : kmh.toDouble();

  Future<void> activateToken(String? token) async {
    String? subject;
    if (token != null) {
      try {
        final data = jsonDecode(utf8.decode(
            base64Url.decode(base64Url.normalize(token.split('.')[1]))));
        subject = data['sub']?.toString();
      } catch (_) {
        /* Invalid tokens are handled by the authentication layer. */
      }
    }
    if (_user == subject) return;
    _user = subject;
    final prefs = await SharedPreferences.getInstance();
    Map<String, dynamic> data = {};
    try {
      data = jsonDecode(prefs.getString('weather.preferences.$subject') ?? '{}')
          as Map<String, dynamic>;
    } catch (_) {}
    tempUnit = data['tempUnit'] == 'F' ? 'F' : 'C';
    windUnit = data['windUnit'] == 'ms' ? 'ms' : 'kmh';
    language = data['language'] == 'en' ? 'en' : 'vi';
    notifyListeners();
  }

  Future<void> update(
      {String? temperature, String? wind, String? locale}) async {
    if (_user == null) throw StateError('No authenticated account');
    final nextTemp = temperature ?? tempUnit;
    final nextWind = wind ?? windUnit;
    final nextLanguage = locale ?? language;
    if (!['C', 'F'].contains(nextTemp) ||
        !['kmh', 'ms'].contains(nextWind) ||
        !['vi', 'en'].contains(nextLanguage))
      throw ArgumentError('Invalid preference');
    final prefs = await SharedPreferences.getInstance();
    final saved = await prefs.setString(
        'weather.preferences.$_user',
        jsonEncode({
          'tempUnit': nextTemp,
          'windUnit': nextWind,
          'language': nextLanguage
        }));
    if (!saved) throw StateError('Unable to save preferences');
    tempUnit = nextTemp;
    windUnit = nextWind;
    language = nextLanguage;
    notifyListeners();
  }
}

class PreferencesScope extends InheritedNotifier<PersonalPreferences> {
  PreferencesScope({super.key, required super.child})
      : super(notifier: PersonalPreferences.instance);
}
