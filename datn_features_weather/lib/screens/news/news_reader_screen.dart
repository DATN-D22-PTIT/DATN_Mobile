import 'package:datn_utilities/index.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'model/news_model.dart';
import 'widgets/body_news_reader_widget.dart';

class NewsReaderScreen extends StatelessWidget {
  final NewsArticleModel article;

  const NewsReaderScreen({super.key, required this.article});

  static Future<void> open(BuildContext context, NewsArticleModel article) =>
      Navigator.of(context).push(
        MaterialPageRoute<void>(
            builder: (_) => NewsReaderScreen(article: article)),
      );

  @override
  Widget build(BuildContext context) {
    PersonalPreferences.watch(context);
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.light,
      ),
      child: BaseScreen(
        title: article.source,
        showAppBar: false,
        backgroundColorBody: ColorApp.white,
        body: BodyNewsReaderWidget(article: article),
      ),
    );
  }
}
