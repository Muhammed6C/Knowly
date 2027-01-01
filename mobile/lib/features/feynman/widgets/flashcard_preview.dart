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
    this.onReviewChoice,
  });

  final int index;
  final int total;
  final String question;
  final String answer;
  final String? hint;
  final bool needsReview;
  final ValueChanged<bool>? onReviewChoice;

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
          borderRadius: BorderRadius.circular(18),
        ),
        child: const Text(
          'Aucune flashcard pour cette notion',
          style: TextStyle(
            fontWeight: FontWeight.w600,
            color: KnowlyColors.textSecondary,
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Flashcard active',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w800,
                color: KnowlyColors.textPrimary,
              ),
            ),
            InkWell(
              onTap: _toggleCard,
              borderRadius: BorderRadius.circular(12),
              child: const Padding(
                padding: EdgeInsets.symmetric(horizontal: 8, vertical: 12),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.refresh_rounded,
                      size: 16,
                      color: KnowlyColors.action,
                    ),
                    SizedBox(width: 4),
                    Text(
                      'Toucher pour retourner',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: KnowlyColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Material(
          color: KnowlyColors.card,
          borderRadius: BorderRadius.circular(20),
          elevation: 2,
          shadowColor: const Color(0x14124F70),
          child: InkWell(
            onTap: _toggleCard,
            borderRadius: BorderRadius.circular(20),
            child: Padding(
              padding: const EdgeInsets.all(16),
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
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          '${_showAnswer ? 'RÉPONSE' : 'QUESTION'} · ${widget.index}/${widget.total}',
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            color: KnowlyColors.action,
                          ),
                        ),
                      ),
                      if (widget.needsReview)
                        Container(
                          width: 10,
                          height: 10,
                          decoration: const BoxDecoration(
                            color: KnowlyColors.warningDot,
                            shape: BoxShape.circle,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    _showAnswer ? widget.answer : widget.question,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: KnowlyColors.textPrimary,
                    ),
                  ),
                  if (!_showAnswer &&
                      widget.hint != null &&
                      widget.hint!.isNotEmpty) ...[
                    const SizedBox(height: 10),
                    Text(
                      'Indice : ${widget.hint}',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: KnowlyColors.textSecondary,
                      ),
                    ),
                  ],
                  if (_showAnswer) ...[
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () => widget.onReviewChoice?.call(false),
                            child: const Text('À revoir'),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: ElevatedButton(
                            onPressed: () => widget.onReviewChoice?.call(true),
                            child: const Text('Je savais'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
