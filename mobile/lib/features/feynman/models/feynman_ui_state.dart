class FeynmanUiState {
  const FeynmanUiState({
    required this.matiereName,
    required this.notionTitle,
    required this.hasPhoto,
    required this.tableauAnalyse,
    required this.hasAudio,
    required this.audioElapsedSec,
    required this.audioDurationSec,
    required this.score,
    required this.pointsValides,
    required this.pointsManquants,
    required this.flashcardIndex,
    required this.flashcardTotal,
    required this.flashcardQuestion,
    required this.flashcardAnswer,
    required this.flashcardHint,
    required this.flashcardNeedsReview,
    this.audioId,
    this.photoId,
    this.isLoading = false,
    this.isOffline = false,
    this.errorMessage,
    this.needsReverification = false,
  });

  final String matiereName;
  final String notionTitle;
  final bool hasPhoto;
  final bool tableauAnalyse;
  final bool hasAudio;
  final int audioElapsedSec;
  final int audioDurationSec;
  final int? score;
  final List<String> pointsValides;
  final List<String> pointsManquants;
  final int flashcardIndex;
  final int flashcardTotal;
  final String flashcardQuestion;
  final String flashcardAnswer;
  final String? flashcardHint;
  final bool flashcardNeedsReview;
  final String? audioId;
  final String? photoId;
  final bool isLoading;
  final bool isOffline;
  final String? errorMessage;
  final bool needsReverification;

  String get masteryLabel {
    final s = score ?? 0;
    if (s >= 80) return 'Maîtrisé';
    if (s >= 50) return 'En progrès';
    return 'À revoir';
  }
}
