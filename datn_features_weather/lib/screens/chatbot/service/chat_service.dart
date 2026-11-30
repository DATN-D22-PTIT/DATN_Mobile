import 'package:datn_utilities/index.dart';

import '../model/chat_model.dart';

/// Trợ lý AI qua gateway `/chat/**`.
class ChatService extends BaseService {
  ChatService(super.client);

  /// Trả lời của AI có thể mất tới ~1 phút (receiveTimeout mặc định là 25 giây).
  static const Duration _aiTimeout = Duration(seconds: 65);

  /// GET /chat/conversations
  Future<List<ChatConversationModel>> getConversations() async {
    final data = await _call('GET', UrlDatn.chatConversations);
    return _list(data).map(ChatConversationModel.fromJson).toList();
  }

  /// POST /chat/conversations
  Future<ChatConversationModel> createConversation() async {
    final data = await _call('POST', UrlDatn.chatConversations,
        body: const <String, dynamic>{});
    return ChatConversationModel.fromJson(_map(data));
  }

  /// DELETE /chat/conversations/{id}
  Future<void> deleteConversation(String id) async {
    await _call('DELETE', UrlDatn.chatConversation(id));
  }

  /// GET /chat/conversations/{id}/messages
  Future<List<ChatMessageModel>> getMessages(String id) async {
    final data = await _call('GET', UrlDatn.chatMessages(id));
    return _list(data).map(ChatMessageModel.fromJson).toList();
  }

  /// POST /chat/conversations/{id}/messages
  Future<ChatReplyModel> sendMessage(
      String id, String message, String locale) async {
    final data = await _call(
      'POST',
      UrlDatn.chatMessages(id),
      body: {'message': message, 'locale': locale},
      timeout: _aiTimeout,
    );
    return ChatReplyModel.fromJson(_map(data));
  }

  /// POST /chat/conversations/{id}/messages/{messageId}/confirm
  Future<ChatMessageModel> confirmAction(String id, String messageId) async {
    final data = await _call(
      'POST',
      UrlDatn.chatConfirm(id, messageId),
      body: const <String, dynamic>{},
      timeout: _aiTimeout,
    );
    return ChatMessageModel.fromJson(_map(data));
  }

  /// POST /chat/conversations/{id}/messages/{messageId}/cancel
  Future<ChatMessageModel> cancelAction(String id, String messageId) async {
    final data =
        await _call('POST', UrlDatn.chatCancel(id, messageId));
    return ChatMessageModel.fromJson(_map(data));
  }

  /// Gọi API, trả về phần `data` của ApiResponse.
  Future<dynamic> _call(
    String method,
    String path, {
    Object? body,
    Duration? timeout,
  }) async {
    final result = await client.fetch<Map<String, dynamic>>(
      _setStreamType<Map<String, dynamic>>(
        Options(method: method, receiveTimeout: timeout).compose(
          client.options,
          path,
          data: body,
        ),
      ),
    );
    return result.data?['data'];
  }

  Map<String, dynamic> _map(dynamic data) =>
      Map<String, dynamic>.from(data as Map);

  List<Map<String, dynamic>> _list(dynamic data) => [
        for (final dynamic e in (data as List<dynamic>? ?? const []))
          Map<String, dynamic>.from(e as Map),
      ];

  RequestOptions _setStreamType<T>(RequestOptions r) {
    if (T != dynamic &&
        !(r.responseType == ResponseType.bytes ||
            r.responseType == ResponseType.stream)) {
      r.responseType = T == String ? ResponseType.plain : ResponseType.json;
    }
    return r;
  }
}
