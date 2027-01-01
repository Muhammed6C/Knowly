import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';
import '../models/feynman_ui_state.dart';
import '../repositories/feynman_repository.dart';
import '../services/feynman_service.dart';
import '../widgets/ai_verification_card.dart';
import '../widgets/board_photo_card.dart';
import '../widgets/flashcard_preview.dart';
import '../widgets/notion_header.dart';
import '../widgets/voice_summary_player.dart';

class FeynmanNotionScreen extends StatefulWidget {
  const FeynmanNotionScreen({
    super.key,
    this.state,
    this.notionId,
    this.repository,
    this.service,
  });

  final FeynmanUiState? state;
  final String? notionId;
  final FeynmanRepository? repository;
  final FeynmanService? service;

  @override
  State<FeynmanNotionScreen> createState() => _FeynmanNotionScreenState();
}

class _FeynmanNotionScreenState extends State<FeynmanNotionScreen> {
  FeynmanUiState? _data;
  bool _loading = false;
  bool _offline = false;
  String? _error;
  StreamSubscription<bool>? _connectivitySubscription;

  @override
  void initState() {
    super.initState();
    _data = widget.state;
    if (widget.notionId != null) {
      _load();
    }
    widget.service?.startPendingMediaRetry();
    _connectivitySubscription = widget.service?.connectivityChanges.listen((
      connected,
    ) {
      if (mounted) {
        setState(() => _offline = !connected);
      }
    });
  }

  @override
  void dispose() {
    _connectivitySubscription?.cancel();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final data = await (widget.repository ?? FeynmanRepository()).load(
        widget.notionId!,
      );
      final offline = await widget.service?.isConnected == false;
      if (!mounted) return;
      setState(() {
        _data = data;
        _offline = offline;
        _loading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _error = 'Impossible de charger la notion';
        _loading = false;
      });
    }
  }

  Future<void> _verify() async {
    final data = _data;
    if (widget.notionId == null ||
        widget.service == null ||
        data?.audioId == null ||
        _offline ||
        _loading) {
      return;
    }

    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final result = await widget.service!.verify(
        notionId: widget.notionId!,
        audioId: data!.audioId!,
        photoId: data.photoId,
      );
      if (!mounted) return;
      setState(() {
        _data = FeynmanUiState(
          matiereName: data.matiereName,
          notionTitle: data.notionTitle,
          hasPhoto: data.hasPhoto,
          tableauAnalyse: result['tableau_analyse'] as bool,
          hasAudio: data.hasAudio,
          audioElapsedSec: data.audioElapsedSec,
          audioDurationSec: data.audioDurationSec,
          score: result['score'] as int,
          pointsValides: result['points_valides'] as List<String>,
          pointsManquants: result['points_manquants'] as List<String>,
          flashcardIndex: data.flashcardIndex,
          flashcardTotal: data.flashcardTotal,
          flashcardQuestion: data.flashcardQuestion,
          flashcardAnswer: data.flashcardAnswer,
          flashcardHint: data.flashcardHint,
          flashcardNeedsReview: data.flashcardNeedsReview,
          audioId: data.audioId,
          photoId: data.photoId,
          needsReverification: false,
        );
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _error = 'Analyse impossible. Réessayer.';
        _loading = false;
      });
    }
  }

  Future<void> _saveReview() async {
    if (widget.notionId == null) return;
    await (widget.repository ?? FeynmanRepository()).saveReview(
      notionId: widget.notionId!,
    );
  }

  @override
  Widget build(BuildContext context) {
    final data = _data;

    if (_loading && data == null) {
      return const Scaffold(
        backgroundColor: KnowlyColors.background,
        body: SafeArea(child: Center(child: CircularProgressIndicator())),
      );
    }

    if (data == null) {
      return const Scaffold(
        backgroundColor: KnowlyColors.background,
        body: SafeArea(
          child: Center(
            child: Text(
              'Aucune donnée locale',
              style: TextStyle(
                color: KnowlyColors.textSecondary,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: KnowlyColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              NotionHeader(
                matiereName: data.matiereName,
                notionTitle: data.notionTitle,
              ),
              const SizedBox(height: 16),
              BoardPhotoCard(
                hasPhoto: data.hasPhoto,
                tableauAnalyse: data.tableauAnalyse,
                onAddPhoto: () {},
              ),
              const SizedBox(height: 16),
              VoiceSummaryPlayer(
                hasAudio: data.hasAudio,
                elapsedSec: data.audioElapsedSec,
                durationSec: data.audioDurationSec,
              ),
              const SizedBox(height: 16),
              AiVerificationCard(
                score: data.score,
                masteryLabel: data.masteryLabel,
                pointsValides: data.pointsValides,
                pointsManquants: data.pointsManquants,
                isLoading: _loading,
                isOffline: _offline,
                errorMessage: _error,
                onStartDuel: null,
                onVerifyWithAi: _verify,
                onRetry: _verify,
                needsReverification: data.needsReverification,
              ),
              const SizedBox(height: 16),
              FlashcardPreview(
                index: data.flashcardIndex,
                total: data.flashcardTotal,
                question: data.flashcardQuestion,
                answer: data.flashcardAnswer,
                hint: data.flashcardHint,
                needsReview: data.flashcardNeedsReview,
                onReviewChoice: (_) => _saveReview(),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}
