import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';
import '../models/matiere_detail_state.dart';
import 'notion_tile.dart';

class DossierSection extends StatelessWidget {
  const DossierSection({
    super.key,
    required this.dossier,
    required this.isExpanded,
    required this.onToggle,
    required this.onNotionTap,
  });

  final DossierSummary dossier;
  final bool isExpanded;
  final VoidCallback onToggle;
  final ValueChanged<String> onNotionTap;

  @override
  Widget build(BuildContext context) {
    final masteryText = dossier.mastery != null ? '${dossier.mastery}%' : '—';
    final count = dossier.notions.length;
    final countText = count == 1 ? '1 notion' : '$count notions';

    return Container(
      decoration: BoxDecoration(
        color: KnowlyColors.card.withValues(alpha: 0.94),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: Colors.white),
        boxShadow: KnowlyShadows.card,
      ),
      child: Column(
        children: [
          Material(
            color: Colors.transparent,
            borderRadius: BorderRadius.circular(22),
            child: InkWell(
              onTap: onToggle,
              borderRadius: BorderRadius.circular(22),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: DossierIllustration.bgColorFor(dossier.name),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      padding: const EdgeInsets.all(8),
                      child: SvgPicture.asset(
                        dossier.illustrationAsset,
                        fit: BoxFit.contain,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            dossier.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                              color: KnowlyColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '$countText · $masteryText',
                            style: TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w600,
                              color: KnowlyColors.textPrimary.withValues(
                                alpha: 0.60,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(
                      width: 48,
                      height: 48,
                      child: Icon(
                        isExpanded ? Icons.remove_rounded : Icons.add_rounded,
                        color: KnowlyColors.textPrimary,
                        size: 22,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          AnimatedCrossFade(
            duration: const Duration(milliseconds: 220),
            crossFadeState: isExpanded
                ? CrossFadeState.showSecond
                : CrossFadeState.showFirst,
            firstChild: const SizedBox.shrink(),
            secondChild: Padding(
              padding: const EdgeInsets.fromLTRB(14, 0, 14, 10),
              child: Column(
                children: [
                  Divider(
                    height: 1,
                    color: KnowlyColors.softBlue.withValues(alpha: 0.9),
                  ),
                  const SizedBox(height: 4),
                  for (final notion in dossier.notions)
                    NotionTile(
                      notion: notion,
                      onTap: () => onNotionTap(notion.id),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
