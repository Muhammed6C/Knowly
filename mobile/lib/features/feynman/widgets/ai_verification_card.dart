import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';

class AiVerificationCard extends StatelessWidget {
  const AiVerificationCard({
    super.key,
    required this.score,
    required this.masteryLabel,
    required this.pointsValides,
    required this.pointsManquants,
    this.onStartDuel,
    this.onVerifyWithAi,
  });

  final int? score;
  final String masteryLabel;
  final List<String> pointsValides;
  final List<String> pointsManquants;
  final VoidCallback? onStartDuel;
  final VoidCallback? onVerifyWithAi;

  @override
  Widget build(BuildContext context) {
    final hasScore = score != null;

    return Container(
      decoration: BoxDecoration(
        color: KnowlyColors.aiCard,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: KnowlyColors.aiCardBorder),
        boxShadow: KnowlyShadows.card,
      ),
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: KnowlyColors.card,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.white, width: 2),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x12124F70),
                      blurRadius: 6,
                      offset: Offset(0, 2),
                    ),
                  ],
                ),
                alignment: Alignment.center,
                child: const Text('🦉', style: TextStyle(fontSize: 24)),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 16,
                          height: 16,
                          decoration: const BoxDecoration(
                            color: KnowlyColors.textPrimary,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.check_rounded,
                            size: 11,
                            color: KnowlyColors.aiCard,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            'VÉRIFICATION FEYNMAN IA',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.7,
                              color: KnowlyColors.textPrimary
                                  .withValues(alpha: 0.75),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      hasScore
                          ? '$score% $masteryLabel — Points clés validés'
                          : 'Analyse IA non effectuée',
                      style: const TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w900,
                        height: 1.25,
                        color: KnowlyColors.textPrimary,
                      ),
                    ),
                    if (hasScore && pointsValides.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        '${pointsValides.join(' & ')} OK',
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          color:
                              KnowlyColors.textPrimary.withValues(alpha: 0.75),
                        ),
                      ),
                    ],
                    if (hasScore && pointsManquants.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        'À revoir : ${pointsManquants.join(', ')}',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color:
                              KnowlyColors.textPrimary.withValues(alpha: 0.65),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            width: double.infinity,
            height: 48,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              boxShadow: KnowlyShadows.fab,
            ),
            child: ElevatedButton.icon(
              onPressed: hasScore ? (onStartDuel ?? () {}) : onVerifyWithAi,
              style: ElevatedButton.styleFrom(
                backgroundColor: KnowlyColors.action,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              icon: Icon(
                hasScore ? Icons.mic_rounded : Icons.auto_awesome,
                size: 18,
              ),
              label: Text(
                hasScore ? 'Lancer le Duel Vocal IA' : 'Vérifier avec l’IA',
                style: const TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
