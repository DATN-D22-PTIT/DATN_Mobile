import 'package:datn_utilities/index.dart';
import 'package:flutter/material.dart';

class MapSearchBarWidget extends StatelessWidget {
  final TextEditingController controller;
  final FocusNode focusNode;
  final ValueChanged<String> onChanged;
  final ValueChanged<String> onSubmitted;
  final VoidCallback onClear;
  final VoidCallback onFilterTap;

  const MapSearchBarWidget({
    super.key,
    required this.controller,
    required this.focusNode,
    required this.onChanged,
    required this.onSubmitted,
    required this.onClear,
    required this.onFilterTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 44,
      padding: const EdgeInsets.only(left: 14, right: 4),
      decoration: BoxDecoration(
        color: ColorApp.mapButton,
        borderRadius: BorderRadius.circular(14),
        boxShadow: const [
          BoxShadow(color: ColorApp.mapShadow, blurRadius: 12, offset: Offset(0, 4)),
        ],
      ),
      child: Row(
        children: [
          const Icon(Icons.search, size: 18, color: ColorApp.mapTextMuted),
          const SizedBox(width: 8),
          Expanded(
            child: TextField(
              controller: controller,
              focusNode: focusNode,
              onChanged: onChanged,
              onSubmitted: onSubmitted,
              textInputAction: TextInputAction.search,
              style: OneUiText.mapSearchInput,
              cursorColor: ColorApp.mapAccent,
              decoration: const InputDecoration(
                isCollapsed: true,
                border: InputBorder.none,
                hintText: LocaleKeys.mapSearchHint,
                hintStyle: OneUiText.mapSearchHint,
              ),
            ),
          ),
          ValueListenableBuilder<TextEditingValue>(
            valueListenable: controller,
            builder: (_, value, __) => IconButton(
              onPressed: value.text.isEmpty ? onFilterTap : onClear,
              splashRadius: 18,
              icon: Icon(
                value.text.isEmpty ? Icons.tune : Icons.close,
                size: 18,
                color: ColorApp.mapTextMuted,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
