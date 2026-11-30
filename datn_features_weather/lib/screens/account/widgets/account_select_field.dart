import 'dart:math' as math;

import 'package:datn_utilities/index.dart';
import 'package:flutter/material.dart';

class AccountSelectField extends StatefulWidget {
  const AccountSelectField({
    super.key,
    required this.label,
    required this.value,
    required this.items,
    required this.onChanged,
    this.hintText = '',
    this.maxMenuHeight = 240,
  });

  final String label;
  final String value;
  final List<DropdownMenuItem<String>> items;
  final ValueChanged<String?>? onChanged;
  final String hintText;
  final double maxMenuHeight;

  @override
  State<AccountSelectField> createState() => _AccountSelectFieldState();
}

class _AccountSelectFieldState extends State<AccountSelectField>
    with SingleTickerProviderStateMixin {
  static const Duration _duration = Duration(milliseconds: 200);
  static const double _rowHeight = 44;

  late final AnimationController _animCtrl;
  final LayerLink _layerLink = LayerLink();
  final GlobalKey _headerKey = GlobalKey();
  OverlayEntry? _entry;

  bool get _isOpen => _entry != null;
  bool get _enabled => widget.onChanged != null;

  bool get _hasSelection => widget.items.any((e) => e.value == widget.value);

  List<DropdownMenuItem<String>> get _orderedItems {
    if (!_hasSelection) return widget.items;
    return [
      ...widget.items.where((e) => e.value == widget.value),
      ...widget.items.where((e) => e.value != widget.value),
    ];
  }

  @override
  void initState() {
    super.initState();
    // Tạo sớm: tạo lười sẽ rơi vào dispose() nếu chưa mở dropdown lần nào.
    _animCtrl = AnimationController(vsync: this, duration: _duration);
  }

  @override
  void dispose() {
    _entry?.remove();
    _entry = null;
    _animCtrl.dispose();
    super.dispose();
  }

  static String _labelOf(DropdownMenuItem<String> item) {
    final child = item.child;
    if (child is Text) {
      return child.data ?? '';
    }
    return '';
  }

  void _toggle() {
    if (!_enabled) return;
    FocusManager.instance.primaryFocus?.unfocus();
    if (_isOpen) {
      _close();
    } else {
      _open();
    }
  }

  void _open() {
    final overlay = Overlay.of(context, rootOverlay: true);
    final entry = OverlayEntry(builder: (_) => _buildOverlay());
    _entry = entry;
    overlay.insert(entry);
    _animCtrl.forward();
    setState(() {});
  }

  void _close() {
    final closing = _entry;
    _animCtrl.reverse().whenCompleteOrCancel(() {
      // Chỉ remove nếu chưa có entry mới được mở đè lên.
      if (_entry == closing) {
        closing?.remove();
        _entry = null;
      }
      if (mounted) setState(() {});
    });
  }

  void _select(DropdownMenuItem<String> option) {
    _close();
    widget.onChanged?.call(option.value);
  }

  Widget _buildOverlay() {
    final triggerBox =
        _headerKey.currentContext?.findRenderObject() as RenderBox?;
    final width = triggerBox?.size.width ?? 200;
    final fade = CurvedAnimation(parent: _animCtrl, curve: Curves.easeOut);
    final slide = Tween<Offset>(
      begin: const Offset(0, -0.08),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _animCtrl, curve: Curves.easeOutCubic));

    // Lật popup lên trên nếu khoảng trống phía dưới quá hẹp.
    bool openUp = false;
    if (triggerBox != null) {
      final triggerRect =
          triggerBox.localToGlobal(Offset.zero) & triggerBox.size;
      final screen = MediaQuery.sizeOf(context);
      final spaceBelow = screen.height - triggerRect.bottom;
      final estimatedMenu = math.min(
          widget.maxMenuHeight, _orderedItems.length * _rowHeight + 12);
      openUp = spaceBelow < estimatedMenu + 24 && triggerRect.top > spaceBelow;
    }

    return Stack(
      children: [
        Positioned.fill(
          child: ModalBarrier(
            color: Colors.transparent,
            dismissible: true,
            onDismiss: _close,
          ),
        ),
        CompositedTransformFollower(
          link: _layerLink,
          showWhenUnlinked: false,
          targetAnchor: openUp ? Alignment.topLeft : Alignment.bottomLeft,
          followerAnchor: openUp ? Alignment.bottomLeft : Alignment.topLeft,
          offset: Offset(0, openUp ? -6 : 6),
          child: SizedBox(
            width: width,
            child: FadeTransition(
              opacity: fade,
              child: SlideTransition(
                position: slide,
                child: Material(
                  type: MaterialType.transparency,
                  child: _buildMenu(),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildMenu() {
    return Container(
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: ColorApp.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: const [
          BoxShadow(
            color: ColorApp.accountPopupShadow,
            blurRadius: 24,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: widget.maxMenuHeight),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final option in _orderedItems)
                _buildOptionRow(option, option.value == widget.value),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildOptionRow(DropdownMenuItem<String> option, bool isSelected) {
    return InkWell(
      onTap: () => _select(option),
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
        child: Text(
          _labelOf(option),
          style: TextStyle(
            fontSize: 14,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
            color: isSelected
                ? ColorApp.accountAccent
                : ColorApp.accountTextStrong,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final selectedLabel = _hasSelection
        ? _labelOf(widget.items.firstWhere((e) => e.value == widget.value))
        : null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 6),
          child: Text(
            widget.label,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: ColorApp.accountTextMuted,
            ),
          ),
        ),
        CompositedTransformTarget(
          link: _layerLink,
          child: Opacity(
            opacity: _enabled ? 1 : 0.5,
            child: InkWell(
              key: _headerKey,
              onTap: _toggle,
              borderRadius: BorderRadius.circular(12),
              child: AnimatedContainer(
                duration: _duration,
                height: 48,
                padding: const EdgeInsets.symmetric(horizontal: 14),
                decoration: BoxDecoration(
                  color: ColorApp.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: _isOpen
                        ? ColorApp.accountAccent
                        : ColorApp.accountBorder,
                    width: _isOpen ? 1.5 : 1,
                  ),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        selectedLabel ??
                            (widget.hintText.isNotEmpty
                                ? widget.hintText
                                : '—'),
                        style: TextStyle(
                          fontSize: 14,
                          color: selectedLabel != null
                              ? ColorApp.accountTextStrong
                              : ColorApp.accountHint,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    AnimatedRotation(
                      turns: _isOpen ? 0.5 : 0,
                      duration: _duration,
                      curve: Curves.easeOutCubic,
                      child: const Icon(
                        Icons.keyboard_arrow_down_rounded,
                        color: ColorApp.accountHint,
                        size: 20,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
