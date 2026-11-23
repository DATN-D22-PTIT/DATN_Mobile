import 'package:datn_utilities/index.dart';
import 'package:flutter/material.dart';

/// Ô nhập của các màn con Tài khoản: nhãn, khung 48px (icon trái), lỗi bên
/// dưới. [controller] null = chỉ xem ([readOnlyText], nền xám,
/// icon khoá bên phải).
class AccountInputField extends StatefulWidget {
  final String label;
  final String icon;
  final TextEditingController? controller;
  final String? readOnlyText;
  final String hint;
  final bool password;
  final String? error;
  final TextInputType keyboardType;
  final TextInputAction textInputAction;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;

  const AccountInputField({
    super.key,
    required this.label,
    required this.icon,
    this.controller,
    this.readOnlyText,
    this.hint = '',
    this.password = false,
    this.error,
    this.keyboardType = TextInputType.text,
    this.textInputAction = TextInputAction.next,
    this.onChanged,
    this.onSubmitted,
  });

  @override
  State<AccountInputField> createState() => _AccountInputFieldState();
}

class _AccountInputFieldState extends State<AccountInputField> {
  final FocusNode _focus = FocusNode();
  bool _obscure = true;

  bool get _readOnly => widget.controller == null;

  @override
  void initState() {
    super.initState();
    _focus.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    PersonalPreferences.watch(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(widget.label, style: OneUiText.accountFieldLabel),
        const SizedBox(height: 6),
        _buildBox(),
        if (widget.error != null)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text(widget.error!, style: OneUiText.accountFieldError),
          ),
      ],
    );
  }

  Widget _buildBox() {
    final Color border = widget.error != null
        ? ColorApp.accountError
        : (_focus.hasFocus ? ColorApp.accountAccent : ColorApp.accountBorder);
    return Container(
      height: 48,
      decoration: BoxDecoration(
        color: _readOnly ? ColorApp.accountFieldDisabledBg : ColorApp.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: border),
      ),
      child: Row(
        children: [
          const SizedBox(width: 14),
          AppSvgIcon(
            widget.icon,
            size: 18,
            color: _readOnly ? ColorApp.accountHint : ColorApp.accountTextMuted,
          ),
          const SizedBox(width: 10),
          Expanded(child: _readOnly ? _buildReadOnly() : _buildInput()),
          if (_readOnly)
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 14),
              child: AppSvgIcon(AppSvgs.lock,
                  size: 16, color: ColorApp.accountHint),
            )
          else if (widget.password)
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => setState(() => _obscure = !_obscure),
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                child: AppSvgIcon(
                  AppSvgs.eye,
                  size: 18,
                  color:
                      _obscure ? ColorApp.accountHint : ColorApp.accountAccent,
                ),
              ),
            )
          else
            const SizedBox(width: 14),
        ],
      ),
    );
  }

  Widget _buildReadOnly() {
    return Text(
      widget.readOnlyText ?? '',
      style: OneUiText.accountFieldDisabled,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    );
  }

  Widget _buildInput() {
    return TextField(
      controller: widget.controller,
      focusNode: _focus,
      obscureText: widget.password && _obscure,
      keyboardType: widget.keyboardType,
      textInputAction: widget.textInputAction,
      onChanged: widget.onChanged,
      onSubmitted: widget.onSubmitted,
      style: OneUiText.accountFieldText,
      cursorColor: ColorApp.accountAccent,
      decoration: InputDecoration.collapsed(
        hintText: widget.hint,
        hintStyle: OneUiText.accountFieldHint,
      ),
    );
  }
}
