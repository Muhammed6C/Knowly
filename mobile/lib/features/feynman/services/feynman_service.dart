import 'dart:async';

import 'package:uuid/uuid.dart';

import '../../../core/network/api_client.dart';
import '../../../core/network/connectivity_service.dart';
import '../repositories/feynman_repository.dart';

class FeynmanService {
  FeynmanService({
    required this._apiClient,
    required this._connectivity,
    required this._repository,
  });

  final ApiClient _apiClient;
  final ConnectivityService _connectivity;
  final FeynmanRepository _repository;

  Future<bool> get isConnected => _connectivity.isConnected;

  Stream<bool> get connectivityChanges => _connectivity.onConnectivityChanged;

  void startPendingMediaRetry() {
    connectivityChanges.listen((connected) {
      if (connected) {
        uploadPendingMedia();
      }
    });
  }

  Future<void> uploadPendingMedia() async {
    if (!await _connectivity.isConnected) return;

    final pending = await _repository.getPendingMedia();
    for (final media in pending) {
      final localPath = media.localPath;
      if (localPath == null) continue;
      try {
        await _apiClient.postMultipart(
          '/notions/${media.notionId}/medias',
          fields: {
            'id': media.id,
            'type': media.type,
            if (media.durationSec != null)
              'duree_sec': media.durationSec.toString(),
          },
          fileField: 'file',
          filePath: localPath,
        );
        await _repository.markMediaUploaded(
          notionId: media.notionId,
          mediaId: media.id,
          type: media.type,
          durationSec: media.durationSec,
        );
      } catch (_) {
        // Keep the local media and leave it pending for the next retry.
      }
    }
  }

  Future<void> uploadMedia({
    required String notionId,
    required String type,
    required String filePath,
    int? durationSec,
  }) async {
    final mediaId = const Uuid().v4();
    await _repository.savePendingMedia(
      notionId: notionId,
      mediaId: mediaId,
      type: type,
      localPath: filePath,
      durationSec: durationSec,
    );

    if (!await _connectivity.isConnected) {
      throw const FeynmanOfflineException();
    }

    try {
      await _apiClient.postMultipart(
        '/notions/$notionId/medias',
        fields: {
          'id': mediaId,
          'type': type,
          if (durationSec != null) 'duree_sec': durationSec.toString(),
        },
        fileField: 'file',
        filePath: filePath,
      );
      await _repository.markMediaUploaded(
        notionId: notionId,
        mediaId: mediaId,
        type: type,
        durationSec: durationSec,
      );
    } on ApiException catch (_) {
      rethrow;
    } on TimeoutException {
      rethrow;
    }
  }

  Future<Map<String, dynamic>> verify({
    required String notionId,
    required String audioId,
    String? photoId,
  }) async {
    if (!await _connectivity.isConnected) {
      throw const FeynmanOfflineException();
    }

    final verificationId = const Uuid().v4();
    final response = await _apiClient
        .post(
          '/notions/$notionId/verification',
          body: {
            'id': verificationId,
            'audio_id': audioId,
            ...photoId == null
                ? const <String, dynamic>{}
                : {'photo_id': photoId},
          },
        )
        .timeout(const Duration(seconds: 60));

    final data = response['data'] as Map<String, dynamic>;
    final result = {
      'id': verificationId,
      'notion_id': notionId,
      'score': data['score'] as int,
      'points_valides': (data['points_valides'] as List<dynamic>? ?? [])
          .map((e) => e.toString())
          .toList(),
      'points_manquants': (data['points_manquants'] as List<dynamic>? ?? [])
          .map((e) => e.toString())
          .toList(),
      'tableau_analyse': data['tableau_analyse'] as bool? ?? false,
    };

    await _repository.saveVerification(
      notionId: notionId,
      verificationId: verificationId,
      audioId: audioId,
      photoId: photoId,
      score: result['score'] as int,
      pointsValides: result['points_valides'] as List<String>,
      pointsManquants: result['points_manquants'] as List<String>,
      tableauAnalyse: result['tableau_analyse'] as bool,
    );
    return result;
  }
}

class FeynmanOfflineException implements Exception {
  const FeynmanOfflineException();
}
