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
        Material(
          color: KnowlyColors.card,
          shape: const CircleBorder(),
          elevation: 1,
          shadowColor: Colors.black12,
          child: InkWell(
            onTap: onBack ?? () => Navigator.maybePop(context),
            customBorder: const CircleBorder(),
            child: const SizedBox(
              width: 48,
              height: 48,
              child: Icon(
                Icons.chevron_left_rounded,
                color: KnowlyColors.textPrimary,
                size: 28,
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
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.8,
                  color: KnowlyColors.action,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                notionTitle,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 20,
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
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: KnowlyColors.softBlue,
            borderRadius: BorderRadius.circular(16),
          ),
          child: const Text(
            'Feynman IA',
            maxLines: 1,
            softWrap: false,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: KnowlyColors.textPrimary,
            ),
          ),
        ),
      ],
    );
  }
}
