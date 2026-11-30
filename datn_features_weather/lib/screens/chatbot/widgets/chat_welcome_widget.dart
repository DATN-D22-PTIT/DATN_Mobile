import 'package:datn_utilities/index.dart';
import 'package:flutter/material.dart';

class ChatWelcomeWidget extends StatelessWidget {
  final ValueChanged<String> onPick;

  const ChatWelcomeWidget({super.key, required this.onPick});

  @override
  Widget build(BuildContext context) {
    PersonalPreferences.watch(context);
    final List<String> suggestions = [
      LocaleKeys.chatSuggestWeather,
      LocaleKeys.chatSuggestAqi,
      LocaleKeys.chatSuggestStorm,
      LocaleKeys.chatSuggestSimulation,
    ];
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 64,
              height: 64,
              alignment: Alignment.center,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  colors: [ColorApp.accountCardTop, ColorApp.accountCardBottom],
                ),
              ),
              child: const AppSvgIcon(AppSvgs.messageCircle,
                  size: 28, color: ColorApp.white),
            ),
            const SizedBox(height: 16),
            Text(
              LocaleKeys.chatWelcomeTitle,
              style: OneUiText.accountPopupTitle,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              LocaleKeys.chatWelcomeHint,
              style: OneUiText.accountMenuSubtitle,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final String text in suggestions)
                  ActionChip(
                    label: Text(text, style: OneUiText.chatChip),
                    backgroundColor: ColorApp.white,
                    side: const BorderSide(color: ColorApp.accountBorder),
                    onPressed: () => onPick(text),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
