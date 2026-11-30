import 'package:datn_utilities/index.dart';
import 'package:flutter/material.dart';

import '../model/chat_model.dart';
import 'chat_pending_action_card.dart';

class ItemChatMessage extends StatelessWidget {
  final ChatMessageModel message;
  final bool busy;
  final VoidCallback onConfirm;
  final VoidCallback onCancel;

  const ItemChatMessage({
    super.key,
    required this.message,
    required this.busy,
    required this.onConfirm,
    required this.onCancel,
  });

  @override
  Widget build(BuildContext context) {
    PersonalPreferences.watch(context);
    final bool isUser = message.isUser;
    final ChatPendingActionModel? action = message.pendingAction;
    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: ConstrainedBox(
        constraints: BoxConstraints(
            maxWidth: MediaQuery.sizeOf(context).width * 0.82),
        child: Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Column(
            crossAxisAlignment:
                isUser ? CrossAxisAlignment.end : CrossAxisAlignment.start,
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color: isUser ? ColorApp.accountAccent : ColorApp.white,
                  borderRadius: BorderRadius.only(
                    topLeft: const Radius.circular(16),
                    topRight: const Radius.circular(16),
                    bottomLeft: Radius.circular(isUser ? 16 : 4),
                    bottomRight: Radius.circular(isUser ? 4 : 16),
                  ),
                  border: isUser
                      ? null
                      : Border.all(color: ColorApp.accountBorder),
                ),
                child: SelectableText(
                  message.content,
                  style:
                      isUser ? OneUiText.chatBubbleUser : OneUiText.chatBubble,
                ),
              ),
              if (action != null) ...[
                const SizedBox(height: 8),
                ChatPendingActionCard(
                  action: action,
                  busy: busy,
                  onConfirm: onConfirm,
                  onCancel: onCancel,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class ChatTypingIndicator extends StatelessWidget {
  const ChatTypingIndicator({super.key});

  @override
  Widget build(BuildContext context) {
    PersonalPreferences.watch(context);
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: ColorApp.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: ColorApp.accountBorder),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(
              width: 14,
              height: 14,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: ColorApp.accountAccent,
              ),
            ),
            const SizedBox(width: 10),
            Text(LocaleKeys.chatThinking, style: OneUiText.accountMenuSubtitle),
          ],
        ),
      ),
    );
  }
}
