import 'package:datn_utilities/index.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../weather/widgets/weather_bottom_nav.dart';
import 'repository/news_repositories.dart';
import 'service/news_service.dart';
import 'widgets/body_news_widget.dart';

class NewsScreen extends StatefulWidget {
  const NewsScreen({super.key});

  @override
  State<NewsScreen> createState() => _NewsScreenState();
}

class _NewsScreenState extends State<NewsScreen> {
  static const SystemUiOverlayStyle _overlayStyle = SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.dark,
    statusBarBrightness: Brightness.light,
  );

  final Dio _dio = DioClient.createDio();

  @override
  Widget build(BuildContext context) {
    PersonalPreferences.watch(context);
    return ChangeNotifierProvider(
      create: (_) => NewsRepositories(NewsService(_dio)),
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: _overlayStyle,
        child: BaseScreen(
          title: LocaleKeys.newsTitle,
          showAppBar: false,
          backgroundColorBody: ColorApp.accountBackground,
          bottomNavigationBar:
              const WeatherBottomNav(activeIndex: WeatherBottomNav.newsIndex),
          body: const BodyNewsWidget(),
        ),
      ),
    );
  }
}
