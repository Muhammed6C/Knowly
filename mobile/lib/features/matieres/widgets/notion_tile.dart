import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';
import '../models/matiere_detail_state.dart';

class NotionTile extends StatelessWidget {
  const NotionTile({super.key, required this.notion, required this.onTap});

  final NotionSummary notion;
  final VoidCallback onTap;

  Color get _badgeBg {
    if (!notion.isReviewed) return KnowlyColors.softBlue;
    if (notion.mastery >= 80) return KnowlyColors.aiCard;
    if (notion.mastery >= 50) return const Color(0xFFFFF3C4);
    return const Color(0xFFFFE2E5);
  }

  Color get _badgeText {
    if (!notion.isReviewed) return KnowlyColors.action;
    if (notion.mastery >= 80) return KnowlyColors.textPrimary;
    if (notion.mastery >= 50) return const Color(0xFF7C5800);
    return const Color(0xFF9E2A3B);
  }

  String get _badgeLabel {
    if (!notion.isReviewed) return 'Nouvelle';
    return '${notion.mastery}%';
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 10),
            child: Row(
              children: [
                Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    color: DossierIllustration.bgColorFor(notion.dossierName),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  padding: const EdgeInsets.all(5),
                  child: SvgPicture.asset(
                    notion.illustrationAsset,
                    fit: BoxFit.contain,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    notion.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: KnowlyColors.textPrimary,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: _badgeBg,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Text(
                    _badgeLabel,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      color: _badgeText,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Icon(
                  Icons.chevron_right_rounded,
                  size: 20,
                  color: KnowlyColors.textPrimary.withValues(alpha: 0.45),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
