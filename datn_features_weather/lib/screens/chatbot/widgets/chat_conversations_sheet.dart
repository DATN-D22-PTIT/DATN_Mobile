import 'package:datn_utilities/index.dart';
import 'package:flutter/material.dart';

import '../repository/chat_repositories.dart';

class ChatConversationsSheet extends StatelessWidget {
  const ChatConversationsSheet({super.key});

  static Future<void> show(BuildContext context) {
    final ChatRepositories repo = context.read<ChatRepositories>();
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: ColorApp.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => ChangeNotifierProvider<ChatRepositories>.value(
        value: repo,
        child: const ChatConversationsSheet(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    PersonalPreferences.watch(context);
    final ChatRepositories repo = context.watch<ChatRepositories>();
    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(
            maxHeight: MediaQuery.sizeOf(context).height * 0.6),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 8),
              child: Text(LocaleKeys.chatHistory,
                  style: OneUiText.accountPopupTitle),
            ),
            if (repo.conversations.isEmpty)
              Padding(
                padding: const EdgeInsets.all(20),
                child: Text(LocaleKeys.chatHistoryEmpty,
                    style: OneUiText.accountMenuSubtitle),
              )
            else
              Flexible(
                child: ListView(
                  shrinkWrap: true,
                  children: [
                    for (final c in repo.conversations)
                      ListTile(
                        selected: c.id == repo.activeId,
                        selectedTileColor: ColorApp.accountPopupIconBg,
                        leading: const AppSvgIcon(AppSvgs.messageCircle,
                            size: 20, color: ColorApp.accountAccent),
                        title: Text(
                          c.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: OneUiText.accountMenuTitle,
                        ),
                        trailing: IconButton(
                          tooltip: LocaleKeys.chatDelete,
                          icon: const AppSvgIcon(AppSvgs.trash,
                              size: 18, color: ColorApp.accountIconRed),
                          onPressed: () => repo.delete(c.id),
                        ),
                        onTap: () {
                          repo.select(c.id);
                          Navigator.of(context).pop();
                        },
                      ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
