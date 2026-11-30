import 'package:datn_utilities/index.dart';
import 'package:flutter/material.dart';

import '../model/account_activity_model.dart';
import '../repository/account_activity_repositories.dart';
import 'account_activity_sheets.dart';
import 'account_sub_header.dart';
import 'item_account_activity.dart';

class BodyAccountActivityWidget extends StatefulWidget {
  const BodyAccountActivityWidget({super.key});

  @override
  State<BodyAccountActivityWidget> createState() =>
      _BodyAccountActivityWidgetState();
}

class _BodyAccountActivityWidgetState extends State<BodyAccountActivityWidget> {
  final ScrollController _scroll = ScrollController();

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_onScroll);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<AccountActivityRepositories>().load();
    });
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scroll.position.pixels >= _scroll.position.maxScrollExtent - 200) {
      context.read<AccountActivityRepositories>().loadMore();
    }
  }

  @override
  Widget build(BuildContext context) {
    PersonalPreferences.watch(context);
    return SafeArea(
      top: false,
      bottom: false,
      child: Column(
        children: [
          AccountSubHeader(
            title: LocaleKeys.accountActivityTitle,
            subtitle: LocaleKeys.accountActivitySubtitle,
          ),
          _buildFilters(),
          const SizedBox(height: 6),
          Expanded(
            child: SelectorBase<AccountActivityRepositories>(
              selector: (ctx, p) => p.statusList,
              contextParrent: context,
              onRepositorySuccess: (repo) => _buildList(),
              onRepositoryNoData: (repo) =>
                  _buildMessage(LocaleKeys.accountActivityEmpty),
              onRepositoryError: (repo) => ErrorIndicator(
                error: (repo as AccountActivityRepositories).error ??
                    LocaleKeys.accountActivityLoadError,
                onTryAgain: repo.load,
              ),
              onRepository: (repo) => const SizedBox.shrink(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilters() {
    final AccountActivityRepositories repo =
        context.watch<AccountActivityRepositories>();
    return SizedBox(
      height: 34,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        children: [
          _FilterChip(
            icon: AppSvgs.calendar,
            label: repo.range.label,
            active: repo.range != AccountActivityRange.all,
            onTap: _pickRange,
          ),
          const SizedBox(width: 8),
          _FilterChip(
            icon: AppSvgs.filter,
            label: repo.action == null
                ? LocaleKeys.accountActionAll
                : (LocaleKeys.auditActions[repo.action] ?? repo.action!),
            active: repo.action != null,
            onTap: _pickAction,
          ),
        ],
      ),
    );
  }

  Widget _buildList() {
    final AccountActivityRepositories repo =
        context.watch<AccountActivityRepositories>();
    final List<_Group> groups = _group(repo.items);
    return RefreshIndicator(
      color: ColorApp.accountAccent,
      onRefresh: () => repo.load(silent: true),
      child: ListView(
        controller: _scroll,
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.fromLTRB(
            20, 10, 20, MediaQuery.paddingOf(context).bottom + 20),
        children: [
          for (final _Group g in groups) ...[
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text(g.label, style: OneUiText.accountGroupLabel),
            ),
            _buildCard(g.items),
            const SizedBox(height: 18),
          ],
          if (repo.loadingMore)
            const Center(
              child: SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: ColorApp.accountAccent,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildCard(List<AccountActivityModel> items) {
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: ColorApp.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: ColorApp.accountBorder),
      ),
      child: Material(
        color: ColorApp.white,
        child: Column(
          children: [
            for (int i = 0; i < items.length; i++) ...[
              if (i > 0)
                const Padding(
                  padding: EdgeInsets.only(left: 60, right: 14),
                  child: Divider(
                      height: 1, thickness: 1, color: ColorApp.accountDivider),
                ),
              ItemAccountActivity(
                item: items[i],
                onTap: () => showAccountActivityDetail(context, items[i]),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildMessage(String text) {
    return Center(child: Text(text, style: OneUiText.accountEmpty));
  }

  Future<void> _pickRange() async {
    final AccountActivityRepositories repo =
        context.read<AccountActivityRepositories>();
    final AccountSheetOption<AccountActivityRange>? picked =
        await showAccountOptionSheet(
      context,
      title: LocaleKeys.accountRangeTitle,
      selected: repo.range,
      options: [
        for (final AccountActivityRange r in AccountActivityRange.values)
          AccountSheetOption(r, r.label),
      ],
    );
    if (picked != null) await repo.setRange(picked.value);
  }

  Future<void> _pickAction() async {
    final AccountActivityRepositories repo =
        context.read<AccountActivityRepositories>();
    final AccountSheetOption<String?>? picked =
        await showAccountOptionSheet<String?>(
      context,
      title: LocaleKeys.accountActionTitle,
      selected: repo.action,
      options: [
        AccountSheetOption(null, LocaleKeys.accountActionAll),
        for (final String a in AccountActivityRepositories.actions)
          AccountSheetOption(a, LocaleKeys.auditActions[a] ?? a),
      ],
    );
    if (picked != null) await repo.setAction(picked.value);
  }

  /// Nhóm theo ngày (giờ địa phương): HÔM NAY, HÔM QUA · dd/MM/yyyy, dd/MM/yyyy.
  static List<_Group> _group(List<AccountActivityModel> items) {
    final DateTime now = DateTime.now();
    final DateTime today = DateTime(now.year, now.month, now.day);
    final List<_Group> groups = [];
    for (final AccountActivityModel it in items) {
      final DateTime t = it.createdAt ?? today;
      final DateTime day = DateTime(t.year, t.month, t.day);
      final int diff = today.difference(day).inDays;
      final String date =
          '${day.day.toString().padLeft(2, '0')}/${day.month.toString().padLeft(2, '0')}/${day.year}';
      final String label = diff == 0
          ? LocaleKeys.accountGroupToday
          : (diff == 1 ? '${LocaleKeys.accountGroupYesterday}$date' : date);
      if (groups.isEmpty || groups.last.label != label)
        groups.add(_Group(label, []));
      groups.last.items.add(it);
    }
    return groups;
  }
}

class _Group {
  final String label;
  final List<AccountActivityModel> items;

  _Group(this.label, this.items);
}

class _FilterChip extends StatelessWidget {
  final String icon;
  final String label;
  final bool active;
  final VoidCallback onTap;

  const _FilterChip({
    required this.icon,
    required this.label,
    required this.active,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    PersonalPreferences.watch(context);
    final Color color =
        active ? ColorApp.accountAccent : ColorApp.accountTextMuted;
    return Material(
      color: active ? ColorApp.accountPopupIconBg : ColorApp.white,
      shape: StadiumBorder(
        side: BorderSide(
            color: active ? ColorApp.accountAccent : ColorApp.accountBorder),
      ),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Row(
            children: [
              AppSvgIcon(icon, size: 14, color: color),
              const SizedBox(width: 6),
              Text(label,
                  style: active
                      ? OneUiText.accountChipActive
                      : OneUiText.accountChip),
              const SizedBox(width: 4),
              AppSvgIcon(AppSvgs.chevronDown, size: 14, color: color),
            ],
          ),
        ),
      ),
    );
  }
}
