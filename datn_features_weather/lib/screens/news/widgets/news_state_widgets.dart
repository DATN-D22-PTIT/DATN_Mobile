import 'package:datn_utilities/index.dart';
import 'package:flutter/material.dart';

import '../model/news_model.dart';
import 'news_format.dart';

class ItemNewsDayHeader extends StatelessWidget {
  final NewsDayEntry entry;
  final DateTime now;

  const ItemNewsDayHeader({super.key, required this.entry, required this.now});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 6, bottom: 2),
      child: Semantics(
        header: true,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Text(NewsFormat.day(entry.day, now), style: OneUiText.newsDay),
            const SizedBox(width: 8),
            Text(LocaleKeys.newsDayCount(entry.count),
                style: OneUiText.newsDayCount),
          ],
        ),
      ),
    );
  }
}

class NewsStateView extends StatelessWidget {
  final String icon;
  final Color tint;
  final Color tintBg;
  final String title;
  final String message;
  final List<Widget> actions;

  const NewsStateView({
    super.key,
    required this.icon,
    required this.tint,
    required this.tintBg,
    required this.title,
    required this.message,
    this.actions = const [],
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 40),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 64,
            height: 64,
            alignment: Alignment.center,
            decoration: BoxDecoration(color: tintBg, shape: BoxShape.circle),
            child: AppSvgIcon(icon, size: 28, color: tint),
          ),
          const SizedBox(height: 14),
          Text(title,
              textAlign: TextAlign.center, style: OneUiText.newsStateTitle),
          const SizedBox(height: 8),
          Text(message,
              textAlign: TextAlign.center, style: OneUiText.newsStateMessage),
          if (actions.isNotEmpty) ...[
            const SizedBox(height: 18),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 10,
              runSpacing: 10,
              children: actions,
            ),
          ],
        ],
      ),
    );
  }
}

class NewsOutlineButton extends StatelessWidget {
  final String icon;
  final String label;
  final VoidCallback onTap;

  const NewsOutlineButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: ColorApp.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(12)),
        side: BorderSide(color: ColorApp.accountAccent),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              AppSvgIcon(icon, size: 16, color: ColorApp.accountAccent),
              const SizedBox(width: 6),
              Text(label, style: OneUiText.newsRetry),
            ],
          ),
        ),
      ),
    );
  }
}

class NewsSkeletonList extends StatefulWidget {
  const NewsSkeletonList({super.key});

  @override
  State<NewsSkeletonList> createState() => _NewsSkeletonListState();
}

class _NewsSkeletonListState extends State<NewsSkeletonList>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
    lowerBound: 0.45,
  )..repeat(reverse: true);

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: LocaleKeys.loading,
      child: FadeTransition(
        opacity: _pulse,
        child: ListView(
          physics: const NeverScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
          children: const [
            Align(alignment: Alignment.centerLeft, child: _Bar(90, 14)),
            SizedBox(height: 12),
            _SkeletonCard(),
            SizedBox(height: 12),
            _SkeletonCard(),
            SizedBox(height: 12),
            _SkeletonCard(),
            SizedBox(height: 12),
            _SkeletonCard(),
          ],
        ),
      ),
    );
  }
}

class _SkeletonCard extends StatelessWidget {
  const _SkeletonCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: ColorApp.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: ColorApp.accountBorder),
      ),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    FractionallySizedBox(
                        widthFactor: 0.95, child: _Bar(null, 12)),
                    SizedBox(height: 8),
                    FractionallySizedBox(
                        widthFactor: 0.75, child: _Bar(null, 12)),
                    SizedBox(height: 14),
                    FractionallySizedBox(
                        widthFactor: 0.9, child: _Bar(null, 9)),
                    SizedBox(height: 8),
                    FractionallySizedBox(
                        widthFactor: 0.65, child: _Bar(null, 9)),
                  ],
                ),
              ),
              SizedBox(width: 12),
              _Bar(92, 92, radius: 12),
            ],
          ),
          SizedBox(height: 12),
          Row(children: [
            _Bar(44, 16, radius: 8),
            SizedBox(width: 8),
            _Bar(80, 9)
          ]),
        ],
      ),
    );
  }
}

class _Bar extends StatelessWidget {
  final double? width;
  final double height;
  final double radius;

  const _Bar(this.width, this.height, {this.radius = 5});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: ColorApp.newsSkeleton,
        borderRadius: BorderRadius.circular(radius),
      ),
    );
  }
}
