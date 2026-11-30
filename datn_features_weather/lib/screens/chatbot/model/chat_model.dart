class ChatConversationModel {
  final String id;
  final String title;

  const ChatConversationModel({required this.id, required this.title});

  factory ChatConversationModel.fromJson(Map<String, dynamic> json) =>
      ChatConversationModel(
        id: json['id']?.toString() ?? '',
        title: json['title'] as String? ?? '',
      );
}

class ChatPendingActionModel {
  final String status;
  final String scenarioName;
  final String? regionCode;
  final String? regionName;
  final int? horizonHours;
  final Map<String, dynamic> modifications;
  final String? sessionId;

  const ChatPendingActionModel({
    required this.status,
    required this.scenarioName,
    this.regionCode,
    this.regionName,
    this.horizonHours,
    this.modifications = const {},
    this.sessionId,
  });

  factory ChatPendingActionModel.fromJson(Map<String, dynamic> json) =>
      ChatPendingActionModel(
        status: json['status'] as String? ?? '',
        scenarioName: json['scenarioName'] as String? ?? '',
        regionCode: json['regionCode'] as String?,
        regionName: json['regionName'] as String?,
        horizonHours: (json['horizonHours'] as num?)?.toInt(),
        modifications: json['modifications'] is Map
            ? Map<String, dynamic>.from(json['modifications'] as Map)
            : const {},
        sessionId: json['sessionId'] as String?,
      );

  bool get isPending => status == 'PENDING';
}

class ChatMessageModel {
  final String id;
  final String role;
  final String content;
  final ChatPendingActionModel? pendingAction;

  const ChatMessageModel({
    required this.id,
    required this.role,
    required this.content,
    this.pendingAction,
  });

  factory ChatMessageModel.fromJson(Map<String, dynamic> json) =>
      ChatMessageModel(
        id: json['id']?.toString() ?? '',
        role: json['role'] as String? ?? 'ASSISTANT',
        content: json['content'] as String? ?? '',
        pendingAction: json['pendingAction'] is Map
            ? ChatPendingActionModel.fromJson(
                Map<String, dynamic>.from(json['pendingAction'] as Map))
            : null,
      );

  bool get isUser => role == 'USER';
}

class ChatReplyModel {
  final ChatConversationModel? conversation;
  final ChatMessageModel userMessage;
  final ChatMessageModel assistantMessage;

  const ChatReplyModel({
    this.conversation,
    required this.userMessage,
    required this.assistantMessage,
  });

  factory ChatReplyModel.fromJson(Map<String, dynamic> json) => ChatReplyModel(
        conversation: json['conversation'] is Map
            ? ChatConversationModel.fromJson(
                Map<String, dynamic>.from(json['conversation'] as Map))
            : null,
        userMessage: ChatMessageModel.fromJson(
            Map<String, dynamic>.from(json['userMessage'] as Map)),
        assistantMessage: ChatMessageModel.fromJson(
            Map<String, dynamic>.from(json['assistantMessage'] as Map)),
      );
}
