import 'package:datn_utilities/index.dart';
import 'package:flutter/material.dart';

import '../repository/chat_repositories.dart';
import 'chat_conversations_sheet.dart';
import 'chat_input_bar.dart';
import 'chat_welcome_widget.dart';
import 'item_chat_message.dart';

class BodyChatbotWidget extends StatefulWidget {
  const BodyChatbotWidget({super.key});

  @override
  State<BodyChatbotWidget> createState() => _BodyChatbotWidgetState();
}

class _BodyChatbotWidgetState extends State<BodyChatbotWidget> {
  final ScrollController _scroll = ScrollController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<ChatRepositories>().init();
    });
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _scrollToEnd() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_scroll.hasClients) return;
      _scroll.animateTo(
        _scroll.position.maxScrollExtent,
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    PersonalPreferences.watch(context);
    return SafeArea(
      top: false,
      child: Column(
        children: [
          AppScreenHeader(
            title: LocaleKeys.chatTitle,
            subtitle: LocaleKeys.chatSubtitle,
            onBack: () => Navigator.of(context).maybePop(),
            trailing: _buildActions(),
          ),
          Expanded(
            child: SelectorBase<ChatRepositories>(
              selector: (ctx, p) => p.statusInit,
              contextParrent: context,
              onRepositorySuccess: (repo) => _buildChat(),
              onRepositoryError: (repo) => ErrorIndicator(
                error: (repo as ChatRepositories).error ??
                    LocaleKeys.chatLoadError,
                onTryAgain: repo.init,
              ),
              onRepository: (repo) => const SizedBox.shrink(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActions() {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          tooltip: LocaleKeys.chatNewChat,
          icon: const AppSvgIcon(AppSvgs.plus, size: 22, color: ColorApp.white),
          onPressed: context.read<ChatRepositories>().newConversation,
        ),
        IconButton(
          tooltip: LocaleKeys.chatHistory,
          icon: const AppSvgIcon(AppSvgs.messageCircle,
              size: 22, color: ColorApp.white),
          onPressed: () => ChatConversationsSheet.show(context),
        ),
      ],
    );
  }

  Widget _buildChat() {
    final ChatRepositories repo = context.watch<ChatRepositories>();
    _scrollToEnd();
    return Column(
      children: [
        Expanded(child: _buildMessages(repo)),
        if (repo.actionError != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 0),
            child: Text(repo.actionError!, style: OneUiText.accountFieldError),
          ),
        ChatInputBar(sending: repo.sending, onSend: repo.send),
      ],
    );
  }

  Widget _buildMessages(ChatRepositories repo) {
    if (repo.loadingMessages) {
      return const Center(
        child: CircularProgressIndicator(color: ColorApp.accountAccent),
      );
    }
    if (repo.messages.isEmpty && !repo.sending) {
      return ChatWelcomeWidget(onPick: repo.send);
    }
    return ListView(
      controller: _scroll,
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      children: [
        for (final message in repo.messages)
          ItemChatMessage(
            key: ValueKey(message.id),
            message: message,
            busy: repo.actionLoadingId == message.id,
            onConfirm: () => repo.confirm(message.id),
            onCancel: () => repo.cancel(message.id),
          ),
        if (repo.sending) const ChatTypingIndicator(),
      ],
    );
  }
}
