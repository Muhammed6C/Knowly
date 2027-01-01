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
    this.onRetry,
    this.isLoading = false,
    this.isOffline = false,
    this.errorMessage,
    this.needsReverification = false,
  });

  final int? score;
  final String masteryLabel;
  final List<String> pointsValides;
  final List<String> pointsManquants;
  final VoidCallback? onStartDuel;
  final VoidCallback? onVerifyWithAi;
  final VoidCallback? onRetry;
  final bool isLoading;
  final bool isOffline;
  final String? errorMessage;
  final bool needsReverification;

  @override
  Widget build(BuildContext context) {
    final hasScore = score != null;
    final actionLabel = isLoading
        ? 'Analyse en cours…'
        : isOffline
        ? 'Connexion requise'
        : hasScore
        ? 'Lancer le Duel Vocal IA'
        : 'Vérifier avec l’IA';
    final actionEnabled = !isLoading && !isOffline;

    return Container(
      decoration: BoxDecoration(
        color: KnowlyColors.aiCard,
        borderRadius: BorderRadius.circular(20),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0D124F70),
            blurRadius: 12,
            offset: Offset(0, 4),
          ),
        ],
      ),
      padding: const EdgeInsets.all(16),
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
                ),
                alignment: Alignment.center,
                child: const Text('🦉', style: TextStyle(fontSize: 26)),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        Icon(
                          Icons.check_circle_rounded,
                          size: 16,
                          color: KnowlyColors.textPrimary,
                        ),
                        SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            'VÉRIFICATION FEYNMAN IA',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.6,
                              color: KnowlyColors.textPrimary,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      hasScore
                          ? '$score% $masteryLabel — Points clés validés${needsReverification ? ' — À revérifier' : ''}'
                          : 'Analyse IA non effectuée',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: KnowlyColors.textPrimary,
                      ),
                    ),
                    if (hasScore && pointsValides.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        'Validés : ${pointsValides.join(', ')}',
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: KnowlyColors.textPrimary,
                        ),
                      ),
                    ],
                    if (hasScore && pointsManquants.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        'À revoir : ${pointsManquants.join(', ')}',
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: KnowlyColors.textSecondary,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (errorMessage != null) ...[
            Text(
              errorMessage!,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: KnowlyColors.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
          ],
          SizedBox(
            width: double.infinity,
            height: 48,
            child: ElevatedButton.icon(
              onPressed: actionEnabled
                  ? (errorMessage != null
                        ? (onRetry ?? onVerifyWithAi)
                        : (hasScore ? onStartDuel : onVerifyWithAi))
                  : null,
              style: ElevatedButton.styleFrom(
                backgroundColor: KnowlyColors.action,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              icon: isLoading
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : Icon(hasScore ? Icons.mic_rounded : Icons.auto_awesome),
              label: Text(
                actionLabel,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
