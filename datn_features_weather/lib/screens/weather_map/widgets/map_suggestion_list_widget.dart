import 'package:datn_utilities/index.dart';
import 'package:flutter/material.dart';

import '../model/map_place_model.dart';

class MapSuggestionListWidget extends StatelessWidget {
  final List<SearchItemModel> items;
  final bool searching;
  final bool completed;
  final ValueChanged<SearchItemModel> onPick;

  const MapSuggestionListWidget({
    super.key,
    required this.items,
    required this.searching,
    required this.completed,
    required this.onPick,
  });

  static Map<String, String> get _groupLabels => {
        SearchItemType.province: LocaleKeys.mapSearchGroupProvince,
        SearchItemType.commune: LocaleKeys.mapSearchGroupCommune,
        SearchItemType.landmark: LocaleKeys.mapSearchGroupLandmark,
        SearchItemType.poi: LocaleKeys.mapSearchGroupPoi,
        SearchItemType.address: LocaleKeys.mapSearchGroupAddress,
      };

  static Map<String, IconData> _groupIcons = {
    SearchItemType.province: Icons.map_outlined,
    SearchItemType.commune: Icons.apartment_outlined,
    SearchItemType.landmark: Icons.flag_outlined,
    SearchItemType.poi: Icons.place_outlined,
    SearchItemType.address: Icons.signpost_outlined,
  };

  @override
  Widget build(BuildContext context) {
    PersonalPreferences.watch(context);
    if (items.isEmpty && !searching && !completed) {
      return const SizedBox.shrink();
    }
    return Container(
      constraints: const BoxConstraints(maxHeight: 360),
      decoration: BoxDecoration(
        color: ColorApp.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: const [
          BoxShadow(
              color: ColorApp.mapShadow, blurRadius: 24, offset: Offset(0, 8)),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(14),
        child: _buildBody(),
      ),
    );
  }

  Widget _buildBody() {
    if (items.isEmpty) {
      return Padding(
        padding: const EdgeInsets.all(16),
        child: searching
            ? const Center(
                child: SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: ColorApp.mapAccent,
                  ),
                ),
              )
            : Text(LocaleKeys.mapSearchEmpty,
                style: OneUiText.mapSuggestSubtitle),
      );
    }
    final List<Widget> rows = [];
    for (final String type in SearchItemType.order) {
      final List<SearchItemModel> group = items
          .where((it) =>
              (SearchItemType.order.contains(it.type)
                  ? it.type
                  : SearchItemType.poi) ==
              type)
          .toList();
      if (group.isEmpty) continue;
      rows.add(_buildGroupHeader(type));
      rows.addAll(group.map(_buildItem));
    }
    return ListView(
      padding: const EdgeInsets.symmetric(vertical: 6),
      shrinkWrap: true,
      children: rows,
    );
  }

  Widget _buildGroupHeader(String type) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 8, 14, 4),
      child: Row(
        children: [
          Icon(_groupIcons[type], size: 14, color: ColorApp.mapTextMuted),
          const SizedBox(width: 6),
          Text(
            (_groupLabels[type] ?? '').toUpperCase(),
            style: OneUiText.mapSuggestGroup,
          ),
        ],
      ),
    );
  }

  Widget _buildItem(SearchItemModel item) {
    return InkWell(
      onTap: () => onPick(item),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              item.name,
              style: OneUiText.mapSuggestName,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            if (item.subtitle?.isNotEmpty ?? false) ...[
              const SizedBox(height: 2),
              Text(
                item.subtitle!,
                style: OneUiText.mapSuggestSubtitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
