import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';

class MasterySummaryCard extends StatelessWidget {
  const MasterySummaryCard({
    super.key,
    required this.mastery,
    required this.toWorkCount,
    this.streakDays = 0,
  });

  final int? mastery;
  final int toWorkCount;
  final int streakDays;

  String get _headline {
    final m = mastery;
    if (m == null) return 'Aucune notion';
    if (m >= 80) return 'Tu y es presque !';
    if (m >= 50) return 'En bonne progression';
    return 'C’est un bon début !';
  }

  String get _subtitle {
    if (mastery == null) {
      return 'Ajoute ta première notion';
    }
    if (toWorkCount == 0) {
      return 'Tout est maîtrisé';
    }
    if (toWorkCount == 1) {
      return '1 notion à travailler';
    }
    return '$toWorkCount notions à travailler';
  }

  @override
  Widget build(BuildContext context) {
    final progress = mastery != null ? (mastery! / 100).clamp(0.0, 1.0) : 0.0;

    return Container(
      decoration: BoxDecoration(
        color: KnowlyColors.coralSoft,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white.withValues(alpha: 0.85)),
        boxShadow: KnowlyShadows.card,
      ),
      padding: const EdgeInsets.fromLTRB(18, 16, 14, 16),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (streakDays > 0) ...[
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.92),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      '🔥 $streakDays jours de suite',
                      style: const TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w800,
                        color: KnowlyColors.textPrimary,
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                ],
                Text(
                  _headline,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                    color: KnowlyColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Container(
                          height: 9,
                          color: Colors.white.withValues(alpha: 0.85),
                          alignment: Alignment.centerLeft,
                          child: FractionallySizedBox(
                            widthFactor: progress,
                            child: Container(
                              decoration: BoxDecoration(
                                color: KnowlyColors.coral,
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Text(
                      mastery != null ? '$mastery%' : '—',
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w900,
                        color: KnowlyColors.textPrimary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  _subtitle,
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: KnowlyColors.textPrimary.withValues(alpha: 0.70),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Container(
            width: 92,
            height: 92,
            decoration: const BoxDecoration(
              color: KnowlyColors.warningDot,
              shape: BoxShape.circle,
            ),
            padding: const EdgeInsets.all(6),
            child: ClipOval(
              child: SvgPicture.asset(
                'assets/illustrations/etudiante.svg',
                fit: BoxFit.contain,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
