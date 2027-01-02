import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';

class MasterySummaryCard extends StatelessWidget {
  const MasterySummaryCard({
    super.key,
    required this.mastery,
    required this.toWorkCount,
  });

  final int? mastery;
  final int toWorkCount;

  String get _headline {
    final m = mastery;
    if (m == null) return 'Aucune notion';
    if (m >= 80) return 'Très bonne maîtrise';
    if (m >= 50) return 'En bonne progression';
    return 'À renforcer';
  }

  String get _subtitle {
    if (mastery == null) {
      return 'Ajoute ta première notion pour commencer';
    }
    if (toWorkCount == 0) {
      return 'Toutes les notions sont maîtrisées';
    }
    if (toWorkCount == 1) {
      return '1 notion à travailler pour progresser';
    }
    return '$toWorkCount notions à travailler pour progresser';
  }

  @override
  Widget build(BuildContext context) {
    final progress = mastery != null ? (mastery! / 100).clamp(0.0, 1.0) : 0.0;

    return Container(
      decoration: BoxDecoration(
        color: KnowlyColors.card.withValues(alpha: 0.94),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white),
        boxShadow: KnowlyShadows.card,
      ),
      padding: const EdgeInsets.all(18),
      child: Row(
        children: [
          SizedBox(
            width: 72,
            height: 72,
            child: CustomPaint(
              painter: _RingPainter(progress: progress),
              child: Center(
                child: Text(
                  mastery != null ? '$mastery%' : '—',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                    color: KnowlyColors.textPrimary,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _headline,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: KnowlyColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  _subtitle,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    height: 1.35,
                    color: KnowlyColors.textPrimary.withValues(alpha: 0.65),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter({required this.progress});

  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    const strokeWidth = 7.0;
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (math.min(size.width, size.height) - strokeWidth) / 2;

    final trackPaint = Paint()
      ..color = KnowlyColors.softBlue
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;

    final activePaint = Paint()
      ..color = KnowlyColors.action
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    canvas.drawCircle(center, radius, trackPaint);
    if (progress > 0) {
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        -math.pi / 2,
        2 * math.pi * progress,
        false,
        activePaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _RingPainter oldDelegate) =>
      oldDelegate.progress != progress;
}
