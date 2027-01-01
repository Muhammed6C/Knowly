import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';

class FlashcardPreview extends StatefulWidget {
  const FlashcardPreview({
    super.key,
    required this.index,
    required this.total,
    required this.question,
    required this.answer,
    this.hint,
    this.needsReview = false,
  });

  final int index;
  final int total;
  final String question;
  final String answer;
  final String? hint;
  final bool needsReview;

  @override
  State<FlashcardPreview> createState() => _FlashcardPreviewState();
}

class _FlashcardPreviewState extends State<FlashcardPreview> {
  bool _showAnswer = false;

  void _toggleCard() => setState(() => _showAnswer = !_showAnswer);

  @override
  Widget build(BuildContext context) {
    if (widget.total == 0) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: KnowlyColors.card,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: KnowlyColors.softBlue),
          boxShadow: KnowlyShadows.card,
        ),
        child: const Text(
          'Aucune flashcard pour cette notion',
          style: TextStyle(
            fontWeight: FontWeight.w700,
            color: KnowlyColors.textSecondary,
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Flashcard active',
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w800,
                  color: KnowlyColors.textPrimary,
                ),
              ),
              InkWell(
                onTap: _toggleCard,
                borderRadius: BorderRadius.circular(12),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 12,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.refresh_rounded,
                        size: 14,
                        color: KnowlyColors.action,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        _showAnswer
                            ? 'Toucher pour revenir'
                            : 'Toucher pour retourner',
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: KnowlyColors.action,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 4),
        Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned(
              left: 10,
              right: 10,
              bottom: -6,
              top: 6,
              child: Container(
                decoration: BoxDecoration(
                  color: KnowlyColors.softBlue,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: KnowlyColors.skyAccent.withValues(alpha: 0.6),
                  ),
                ),
              ),
            ),
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 260),
              transitionBuilder: (child, anim) =>
                  FadeTransition(opacity: anim, child: child),
              child: _showAnswer ? _buildBackCard() : _buildFrontCard(),
            ),
          ],
        ),
        const SizedBox(height: 8),
      ],
    );
  }

  Widget _buildFrontCard() {
    return Container(
      key: const ValueKey('front'),
      decoration: BoxDecoration(
        color: KnowlyColors.card,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: KnowlyColors.skyAccent.withValues(alpha: 0.6),
        ),
        boxShadow: KnowlyShadows.card,
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(20),
        child: InkWell(
          onTap: _toggleCard,
          borderRadius: BorderRadius.circular(20),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: KnowlyColors.softBlue,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        'QUESTION · ${widget.index}/${widget.total}',
                        style: const TextStyle(
                          fontFamily: KnowlyFonts.flashcard,
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          color: KnowlyColors.action,
                        ),
                      ),
                    ),
                    if (widget.needsReview)
                      Container(
                        width: 8,
                        height: 8,
                        decoration: const BoxDecoration(
                          color: KnowlyColors.warningDot,
                          shape: BoxShape.circle,
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  widget.question,
                  style: const TextStyle(
                    fontFamily: KnowlyFonts.flashcard,
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    height: 1.4,
                    color: KnowlyColors.textPrimary,
                  ),
                ),
                if (widget.hint != null && widget.hint!.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Text(
                    'Indice : ${widget.hint}',
                    style: TextStyle(
                      fontFamily: KnowlyFonts.flashcard,
                      fontSize: 10.5,
                      fontWeight: FontWeight.w600,
                      color: KnowlyColors.textPrimary.withValues(alpha: 0.50),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBackCard() {
    return Container(
      key: const ValueKey('back'),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [KnowlyColors.card, KnowlyColors.softBlue],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: KnowlyColors.action.withValues(alpha: 0.5),
        ),
        boxShadow: KnowlyShadows.card,
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(20),
        child: InkWell(
          onTap: _toggleCard,
          borderRadius: BorderRadius.circular(20),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: KnowlyColors.aiCard,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        'RÉPONSE · ${widget.index}/${widget.total}',
                        style: const TextStyle(
                          fontFamily: KnowlyFonts.flashcard,
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          color: KnowlyColors.textPrimary,
                        ),
                      ),
                    ),
                    const Icon(
                      Icons.check_circle_rounded,
                      size: 16,
                      color: KnowlyColors.action,
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  widget.answer,
                  style: const TextStyle(
                    fontFamily: KnowlyFonts.flashcard,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    height: 1.4,
                    color: KnowlyColors.textPrimary,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
