import 'package:datn_utilities/index.dart';
import 'package:flutter/material.dart';

class DetailHeaderWidget extends StatelessWidget {
  final String title;
  final String subtitle;

  const DetailHeaderWidget({
    super.key,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    PersonalPreferences.watch(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        InkWell(
          onTap: () => Navigator.of(context).pop(),
          customBorder: const CircleBorder(),
          child: Container(
            width: 38,
            height: 38,
            decoration: const BoxDecoration(
              color: ColorApp.weatherIconButton,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.chevron_left,
              size: 22,
              color: ColorApp.weatherTextPrimary,
            ),
          ),
        ),
        const SizedBox(height: 14),
        Text(title, style: OneUiText.weatherDetailTitle),
        const SizedBox(height: 4),
        Text(
          subtitle,
          style: OneUiText.weatherDetailSubtitle,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }
}
