import 'package:flutter/material.dart';
import 'screens/weather/weather_screen.dart';

class RoutesEOffice {
  static const String weatherScreen = "/";
  static const String menuEOfficeScreen = "/menuEOfficeHome";
  static const String documentListScreen = "/DocumentListScreen";
  static const String evaluateScreenRoute = "/EvaluateScreen";
  static const String processingSwitch = "/ProcessingSwitch";
  static const String historyProcessedScreen = "/HistoryProcessedScreen";
  static const String docInfoExChangeScreen = "/DocInfoExChangeScreen";
  static const String loginSmartCaScreen = "/LoginSmartCaScreen";
  static const String issueNumberScreen = "/IssueNumberScreen";
  static const String newEOfficeScreen = "/NewEOfficeScreen";
}

class RouteGeneratorEOffice {
  final VoidCallback? callbackHome;
  RouteGeneratorEOffice({this.callbackHome});

  static RouteSettings? routeOfficeSettings;

  Route<dynamic> generateRoute(RouteSettings routeSettings) {
    routeOfficeSettings = routeSettings;
    switch (routeSettings.name) {
      case RoutesEOffice.weatherScreen:
        return MaterialPageRoute(
          builder: (_) => const WeatherScreen(),
          settings: routeSettings,
        );
      default:
        return MaterialPageRoute(
          builder: (_) => Scaffold(
            appBar: AppBar(title: const Text("Chưa hoàn thiện")),
            body: Center(
              child:
                  Text("Màn hình ${routeSettings.name} chưa được phát triển."),
            ),
          ),
          settings: routeSettings,
        );
    }
  }
}
