import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';

class NotionHeader extends StatelessWidget {
  const NotionHeader({
    super.key,
    required this.matiereName,
    required this.notionTitle,
    this.onBack,
  });

  final String matiereName;
  final String notionTitle;
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Container(
          decoration: BoxDecoration(
            color: KnowlyColors.card,
            shape: BoxShape.circle,
            border: Border.all(color: KnowlyColors.softBlue),
            boxShadow: KnowlyShadows.card,
          ),
          child: Material(
            color: Colors.transparent,
            shape: const CircleBorder(),
            child: InkWell(
              onTap: onBack ?? () => Navigator.maybePop(context),
              customBorder: const CircleBorder(),
              child: const SizedBox(
                width: 48,
                height: 48,
                child: Icon(
                  Icons.chevron_left_rounded,
                  color: KnowlyColors.textPrimary,
                  size: 26,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                matiereName.toUpperCase(),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.9,
                  color: KnowlyColors.action,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                notionTitle,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  height: 1.15,
                  color: KnowlyColors.textPrimary,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
          decoration: BoxDecoration(
            color: KnowlyColors.softBlue,
            borderRadius: BorderRadius.circular(20),
          ),
          child: const Text(
            'Feynman IA',
            maxLines: 1,
            softWrap: false,
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w800,
              color: KnowlyColors.action,
            ),
          ),
        ),
      ],
    );
  }
}
