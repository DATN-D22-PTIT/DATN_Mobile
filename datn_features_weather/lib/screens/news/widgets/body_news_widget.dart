import 'package:datn_utilities/index.dart';
import 'package:flutter/material.dart';

import '../model/news_model.dart';
import '../news_reader_screen.dart';
import '../repository/news_repositories.dart';
import 'item_news_card.dart';
import 'news_format.dart';
import 'news_state_widgets.dart';

class BodyNewsWidget extends StatefulWidget {
  const BodyNewsWidget({super.key});

  @override
  State<BodyNewsWidget> createState() => _BodyNewsWidgetState();
}

class _BodyNewsWidgetState extends State<BodyNewsWidget>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<NewsRepositories>()
        ..load()
        ..startAutoRefresh();
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final NewsRepositories repo = context.read<NewsRepositories>();
    if (state == AppLifecycleState.resumed) {
      repo.onResumed();
    } else if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.hidden) {
      repo.stopAutoRefresh();
    }
  }

  Future<void> _refresh() {
    final NewsRepositories repo = context.read<NewsRepositories>();
    final bool hasContent = repo.hasData || repo.statusList == Status.noData;
    return repo.load(silent: hasContent);
  }

  @override
  Widget build(BuildContext context) {
    PersonalPreferences.watch(context);
    return Column(
      children: [
        _NewsHeader(onRefresh: _refresh),
        Expanded(
          child: SelectorBase<NewsRepositories>(
            selector: (ctx, p) => p.statusList,
            contextParrent: context,
            onRepositoryLoading: (_) => const NewsSkeletonList(),
            onRepositorySuccess: (_) => _NewsList(onRefresh: _refresh),
            onRepositoryNoData: (_) => _scrollableState(
              NewsStateView(
                icon: AppSvgs.inbox,
                tint: ColorApp.accountTextMuted,
                tintBg: ColorApp.newsMutedBg,
                title: LocaleKeys.newsEmpty,
                message: LocaleKeys.newsEmptyHint,
              ),
            ),
            onRepositoryError: (repo) {
              final NewsRepositories r = repo as NewsRepositories;
              final bool network = r.errorKind == NewsErrorKind.network;
              return _scrollableState(
                NewsStateView(
                  icon: network ? AppSvgs.wifiOff : AppSvgs.alertCircle,
                  tint: ColorApp.accountIconRed,
                  tintBg: ColorApp.newsErrorBg,
                  title: LocaleKeys.newsLoadError,
                  message: r.error ?? LocaleKeys.commonError,
                  actions: [
                    NewsOutlineButton(
                      icon: AppSvgs.refreshCw,
                      label: LocaleKeys.retry,
                      onTap: r.load,
                    ),
                  ],
                ),
              );
            },
            onRepository: (_) => const SizedBox.shrink(),
          ),
        ),
      ],
    );
  }

  Widget _scrollableState(Widget child) {
    return RefreshIndicator(
      color: ColorApp.accountAccent,
      onRefresh: _refresh,
      child: LayoutBuilder(
        builder: (context, constraints) => SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight),
            child: Center(child: child),
          ),
        ),
      ),
    );
  }
}

class _NewsHeader extends StatelessWidget {
  final Future<void> Function() onRefresh;

  const _NewsHeader({required this.onRefresh});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 12),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(LocaleKeys.newsTitle,
                      style: OneUiText.newsTitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis),
                  const _HeaderSubtitle(),
                ],
              ),
            ),
            const SizedBox(width: 12),
            _RefreshButton(onTap: onRefresh),
          ],
        ),
      ),
    );
  }
}

class _HeaderSubtitle extends StatelessWidget {
  const _HeaderSubtitle();

  @override
  Widget build(BuildContext context) {
    final List<String> sources =
        context.select((NewsRepositories r) => r.sources);
    final DateTime? fetchedAt =
        context.select((NewsRepositories r) => r.fetchedAt);
    final List<String> parts = [
      if (sources.isNotEmpty) sources.join(', '),
      if (fetchedAt != null) NewsFormat.updated(fetchedAt, DateTime.now()),
    ];
    if (parts.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 2),
      child: Text(parts.join(' · '),
          style: OneUiText.newsSubtitle,
          maxLines: 1,
          overflow: TextOverflow.ellipsis),
    );
  }
}

class _RefreshButton extends StatelessWidget {
  final Future<void> Function() onTap;

  const _RefreshButton({required this.onTap});

  @override
  Widget build(BuildContext context) {
    final bool busy = context.select(
        (NewsRepositories r) => r.refreshing || r.statusList == Status.loading);
    return Tooltip(
      message: LocaleKeys.newsRefresh,
      child: Material(
        color: ColorApp.white,
        shape:
            const CircleBorder(side: BorderSide(color: ColorApp.accountBorder)),
        elevation: 0,
        shadowColor: ColorApp.accountPopupShadow,
        child: InkWell(
          customBorder: const CircleBorder(),
          // Luôn bấm được: bấm lại khi đang tải thì huỷ lượt cũ, gọi lượt mới.
          onTap: onTap,
          child: SizedBox.square(
            dimension: 36,
            child: Center(
              child: busy
                  ? const SizedBox.square(
                      dimension: 16,
                      child: CircularProgressIndicator(
                          strokeWidth: 2, color: ColorApp.accountAccent),
                    )
                  : const AppSvgIcon(AppSvgs.refreshCw,
                      size: 18, color: ColorApp.accountTextStrong),
            ),
          ),
        ),
      ),
    );
  }
}

class _NewsList extends StatelessWidget {
  final Future<void> Function() onRefresh;

  const _NewsList({required this.onRefresh});

  @override
  Widget build(BuildContext context) {
    final List<NewsEntry> entries =
        context.select((NewsRepositories r) => r.entries);
    final List<String> sources = context.read<NewsRepositories>().sources;
    final DateTime now = DateTime.now();
    final bool hasNote = sources.isNotEmpty;
    final int offset = hasNote ? 1 : 0;
    return RefreshIndicator(
      color: ColorApp.accountAccent,
      onRefresh: onRefresh,
      child: ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
        itemCount: entries.length + offset,
        findChildIndexCallback: (key) {
          if (key is! ValueKey<String>) return null;
          final int i = entries.indexWhere(
              (e) => e is NewsArticleEntry && e.article.id == key.value);
          return i < 0 ? null : i + offset;
        },
        itemBuilder: (context, index) {
          if (hasNote && index == 0) return _SourceNote(sources: sources);
          final NewsEntry entry = entries[index - offset];
          return switch (entry) {
            NewsDayEntry() => ItemNewsDayHeader(entry: entry, now: now),
            NewsArticleEntry(:final article) => Padding(
                key: ValueKey<String>(article.id),
                padding: const EdgeInsets.only(top: 12),
                child: ItemNewsCard(
                  article: article,
                  now: now,
                  onTap: () => NewsReaderScreen.open(context, article),
                ),
              ),
          };
        },
      ),
    );
  }
}

class _SourceNote extends StatelessWidget {
  final List<String> sources;

  const _SourceNote({required this.sources});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: ColorApp.newsNoteBg,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(top: 1),
            child: AppSvgIcon(AppSvgs.info,
                size: 14, color: ColorApp.accountTextMuted),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(LocaleKeys.newsSourceNote(sources.join(', ')),
                style: OneUiText.newsNote),
          ),
        ],
      ),
    );
  }
}
