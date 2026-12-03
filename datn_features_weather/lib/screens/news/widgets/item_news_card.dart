import 'package:datn_utilities/index.dart';
import 'package:flutter/material.dart';

import '../model/news_model.dart';
import 'news_format.dart';

class ItemNewsCard extends StatelessWidget {
  final NewsArticleModel article;

  final DateTime now;
  final VoidCallback onTap;

  const ItemNewsCard({
    super.key,
    required this.article,
    required this.now,
    required this.onTap,
  });

  static const double thumbSize = 92;
  static const BorderRadius _radius = BorderRadius.all(Radius.circular(16));

  @override
  Widget build(BuildContext context) {
    final bool hasImage = article.imageUrl != null;
    return Semantics(
      button: true,
      label: article.title,
      excludeSemantics: true,
      child: Material(
        color: ColorApp.white,
        shape: const RoundedRectangleBorder(
          borderRadius: _radius,
          side: BorderSide(color: ColorApp.accountBorder),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: _buildText(hasImage)),
                    if (hasImage) ...[
                      const SizedBox(width: 12),
                      _Thumbnail(url: article.imageUrl!),
                    ],
                  ],
                ),
                const SizedBox(height: 12),
                _buildMeta(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildText(bool hasImage) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          article.title,
          maxLines: 3,
          overflow: TextOverflow.ellipsis,
          style: OneUiText.newsCardTitle,
        ),
        if (article.summary.isNotEmpty) ...[
          const SizedBox(height: 6),
          Text(
            article.summary,
            maxLines: hasImage ? 2 : 3,
            overflow: TextOverflow.ellipsis,
            style: OneUiText.newsCardSummary,
          ),
        ],
      ],
    );
  }

  Widget _buildMeta() {
    final String time = NewsFormat.published(article.publishedAt, now);
    return Row(
      children: [
        Expanded(
          child: Row(
            children: [
              Flexible(
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: const BoxDecoration(
                    color: ColorApp.newsSourceBg,
                    borderRadius: BorderRadius.all(Radius.circular(999)),
                  ),
                  child: Text(
                    article.source,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: OneUiText.newsSource,
                  ),
                ),
              ),
              if (time.isNotEmpty) ...[
                const Text('  ·  ', style: OneUiText.newsTime),
                Text(time, maxLines: 1, style: OneUiText.newsTime),
              ],
            ],
          ),
        ),
        const SizedBox(width: 8),
        Text(LocaleKeys.newsRead, style: OneUiText.newsRead),
        const SizedBox(width: 4),
        const AppSvgIcon(AppSvgs.externalLink,
            size: 13, color: ColorApp.accountAccent),
      ],
    );
  }
}

class _Thumbnail extends StatelessWidget {
  final String url;

  const _Thumbnail({required this.url});

  static const Widget _fallback = DecoratedBox(
    decoration: BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [ColorApp.newsThumbTop, ColorApp.newsThumbBottom],
      ),
    ),
    child: Center(
      child: AppSvgIcon(AppSvgs.newspaper, size: 26, color: ColorApp.white),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final int px =
        (ItemNewsCard.thumbSize * MediaQuery.devicePixelRatioOf(context))
            .round();
    return ClipRRect(
      borderRadius: const BorderRadius.all(Radius.circular(12)),
      child: SizedBox.square(
        dimension: ItemNewsCard.thumbSize,
        child: AppNetworkImage(
          url: url,
          cacheHeight: px,
          placeholder: const ColoredBox(color: ColorApp.newsSkeleton),
          errorWidget: _fallback,
        ),
      ),
    );
  }
}
