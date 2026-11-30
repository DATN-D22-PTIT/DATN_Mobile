import 'package:datn_utilities/index.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'repository/chat_repositories.dart';
import 'service/chat_service.dart';
import 'widgets/body_chatbot_widget.dart';

/// Trợ lý AI
class ChatbotScreen extends StatefulWidget {
  const ChatbotScreen({super.key});

  @override
  State<ChatbotScreen> createState() => _ChatbotScreenState();
}

class _ChatbotScreenState extends State<ChatbotScreen> {
  final Dio _dio = DioClient.createDio();

  @override
  Widget build(BuildContext context) {
    PersonalPreferences.watch(context);
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => ChatRepositories(ChatService(_dio)),
        ),
      ],
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.dark,
        child: BaseScreen(
          title: LocaleKeys.chatTitle,
          showAppBar: false,
          backgroundColorBody: ColorApp.accountBackground,
          body: const BodyChatbotWidget(),
        ),
      ),
    );
  }
}
