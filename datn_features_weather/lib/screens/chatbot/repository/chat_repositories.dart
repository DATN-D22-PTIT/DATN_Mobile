import 'package:datn_utilities/index.dart';

import '../../account/repository/account_api_error.dart';
import '../model/chat_model.dart';
import '../service/chat_service.dart';

class ChatRepositories extends BaseRepository<ChatService> {
  ChatRepositories(super.service);

  Status statusInit = Status.none;
  List<ChatConversationModel> conversations = [];
  List<ChatMessageModel> messages = [];

  String? activeId;

  bool loadingMessages = false;
  bool sending = false;
  String? actionLoadingId;

  String? actionError;

  Future<void> init() async {
    startLoading(() => statusInit = Status.loading);
    try {
      conversations = await service.getConversations();
      activeId = conversations.isEmpty ? null : conversations.first.id;
      messages = activeId == null ? [] : await service.getMessages(activeId!);
      finishLoading(() => statusInit = Status.loaded);
    } catch (e) {
      errorMessage =
          AccountApiError.isSession(e) ? null : AccountApiError.from(e).message;
      receivedError(() => statusInit = Status.error);
    }
  }

  void newConversation() {
    activeId = null;
    messages = [];
    actionError = null;
    notifyListeners();
  }

  Future<void> select(String id) async {
    if (id == activeId) return;
    activeId = id;
    messages = [];
    actionError = null;
    loadingMessages = true;
    notifyListeners();
    try {
      final List<ChatMessageModel> loaded = await service.getMessages(id);
      if (activeId == id) messages = loaded;
    } catch (e) {
      actionError = _message(e, LocaleKeys.chatLoadError);
    }
    loadingMessages = false;
    notifyListeners();
  }

  Future<void> delete(String id) async {
    try {
      await service.deleteConversation(id);
    } catch (e) {
      actionError = _message(e, LocaleKeys.chatDeleteError);
      notifyListeners();
      return;
    }
    conversations = conversations.where((c) => c.id != id).toList();
    if (id == activeId) {
      activeId = null;
      messages = [];
      if (conversations.isNotEmpty) {
        await select(conversations.first.id);
        return;
      }
    }
    notifyListeners();
  }

  Future<bool> send(String text) async {
    final String content = text.trim();
    if (content.isEmpty || sending) return false;
    actionError = null;
    sending = true;
    final ChatMessageModel pending =
        ChatMessageModel(id: '_pending', role: 'USER', content: content);
    messages = [...messages, pending];
    notifyListeners();
    try {
      String? id = activeId;
      if (id == null) {
        final ChatConversationModel created = await service.createConversation();
        id = created.id;
        activeId = id;
        conversations = [created, ...conversations];
      }
      final ChatReplyModel reply = await service.sendMessage(
        id,
        content,
        PersonalPreferences.instance.english ? 'en' : 'vi',
      );
      messages = [
        ...messages.where((m) => m.id != pending.id),
        reply.userMessage,
        reply.assistantMessage,
      ];
      final ChatConversationModel? updated = reply.conversation;
      if (updated != null) {
        conversations = [
          updated,
          ...conversations.where((c) => c.id != updated.id),
        ];
      }
      sending = false;
      notifyListeners();
      return true;
    } catch (e) {
      messages = messages.where((m) => m.id != pending.id).toList();
      actionError = _message(e, LocaleKeys.chatSendError);
      sending = false;
      notifyListeners();
      return false;
    }
  }

  Future<void> confirm(String messageId) => _resolve(messageId, true);

  Future<void> cancel(String messageId) => _resolve(messageId, false);

  Future<void> _resolve(String messageId, bool confirm) async {
    final String? id = activeId;
    if (id == null || actionLoadingId != null) return;
    actionError = null;
    actionLoadingId = messageId;
    notifyListeners();
    try {
      final ChatMessageModel updated = confirm
          ? await service.confirmAction(id, messageId)
          : await service.cancelAction(id, messageId);
      messages = [for (final m in messages) m.id == messageId ? updated : m];
    } catch (e) {
      actionError = _message(e, LocaleKeys.chatActionError);
    }
    actionLoadingId = null;
    notifyListeners();
  }

  /// Lỗi phiên đã được AuthInterceptor xử lý nên dùng thông báo chung.
  String _message(Object e, String fallback) =>
      AccountApiError.isSession(e) ? fallback : AccountApiError.from(e).message;
}
