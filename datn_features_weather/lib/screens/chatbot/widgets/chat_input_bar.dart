import 'package:datn_utilities/index.dart';
import 'package:flutter/material.dart';

class ChatInputBar extends StatefulWidget {
  final bool sending;
  final Future<bool> Function(String text) onSend;

  const ChatInputBar({super.key, required this.sending, required this.onSend});

  @override
  State<ChatInputBar> createState() => _ChatInputBarState();
}

class _ChatInputBarState extends State<ChatInputBar> {
  final TextEditingController _controller = TextEditingController();

  @override
  void initState() {
    super.initState();
    _controller.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  bool get _canSend => !widget.sending && _controller.text.trim().isNotEmpty;

  Future<void> _submit() async {
    if (!_canSend) return;
    final String text = _controller.text;
    _controller.clear();
    final bool ok = await widget.onSend(text);
    // Gửi lỗi: trả lại nội dung để người dùng gửi lại.
    if (!ok && mounted && _controller.text.isEmpty) _controller.text = text;
  }

  @override
  Widget build(BuildContext context) {
    PersonalPreferences.watch(context);
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 10, 12, 12),
      decoration: const BoxDecoration(
        color: ColorApp.white,
        border: Border(top: BorderSide(color: ColorApp.accountBorder)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: TextField(
              controller: _controller,
              enabled: !widget.sending,
              minLines: 1,
              maxLines: 4,
              maxLength: 2000,
              textInputAction: TextInputAction.send,
              onSubmitted: (_) => _submit(),
              style: OneUiText.chatInput,
              decoration: InputDecoration(
                counterText: '',
                hintText: LocaleKeys.chatPlaceholder,
                hintStyle: OneUiText.accountMenuSubtitle,
                filled: true,
                fillColor: ColorApp.accountBackground,
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(20),
                  borderSide: const BorderSide(color: ColorApp.accountBorder),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(20),
                  borderSide: const BorderSide(color: ColorApp.accountBorder),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(20),
                  borderSide: const BorderSide(color: ColorApp.accountAccent),
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          Material(
            color: _canSend ? ColorApp.accountAccent : ColorApp.accountBorder,
            shape: const CircleBorder(),
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: _canSend ? _submit : null,
              child: const SizedBox(
                width: 44,
                height: 44,
                child: Center(
                  child: AppSvgIcon(AppSvgs.send,
                      size: 20, color: ColorApp.white),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
