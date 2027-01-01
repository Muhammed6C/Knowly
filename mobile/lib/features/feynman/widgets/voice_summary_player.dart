import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';

class VoiceSummaryPlayer extends StatefulWidget {
  const VoiceSummaryPlayer({
    super.key,
    required this.hasAudio,
    required this.elapsedSec,
    required this.durationSec,
    this.onRecordAudio,
  });

  final bool hasAudio;
  final int elapsedSec;
  final int durationSec;
  final VoidCallback? onRecordAudio;

  @override
  State<VoiceSummaryPlayer> createState() => _VoiceSummaryPlayerState();
}

class _VoiceSummaryPlayerState extends State<VoiceSummaryPlayer> {
  static const List<double> _waveHeights = [
    12, 20, 14, 28, 18, 32, 24, 14, 26, 20, 30, 16,
    22, 12, 24, 18, 14, 22, 28, 16, 20, 14, 18, 12,
  ];

  bool _isPlaying = false;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: KnowlyColors.card,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: KnowlyColors.softBlue),
        boxShadow: KnowlyShadows.card,
      ),
      padding: const EdgeInsets.all(14),
      child: widget.hasAudio ? _buildPlayer() : _buildEmptyState(),
    );
  }

  Widget _buildPlayer() {
    final progress = widget.durationSec > 0
        ? (widget.elapsedSec / widget.durationSec).clamp(0.0, 1.0)
        : 0.0;
    final activeBars = (_waveHeights.length * progress).round();

    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: KnowlyColors.softBlue,
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.volume_up_rounded,
                    size: 14,
                    color: KnowlyColors.action,
                  ),
                  SizedBox(width: 5),
                  Text(
                    'Résumé Vocal',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      color: KnowlyColors.action,
                    ),
                  ),
                ],
              ),
            ),
            Text(
              '${_formatDuration(widget.elapsedSec)} / ${_formatDuration(widget.durationSec)}',
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w800,
                fontFeatures: const [FontFeature.tabularFigures()],
                color: KnowlyColors.textPrimary.withValues(alpha: 0.65),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Container(
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                boxShadow: KnowlyShadows.fab,
              ),
              child: Material(
                color: KnowlyColors.action,
                shape: const CircleBorder(),
                child: InkWell(
                  onTap: () => setState(() => _isPlaying = !_isPlaying),
                  customBorder: const CircleBorder(),
                  child: SizedBox(
                    width: 48,
                    height: 48,
                    child: Icon(
                      _isPlaying
                          ? Icons.pause_rounded
                          : Icons.play_arrow_rounded,
                      color: Colors.white,
                      size: 26,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: SizedBox(
                height: 36,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: List.generate(_waveHeights.length, (i) {
                    return AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      width: 4,
                      height: _waveHeights[i],
                      decoration: BoxDecoration(
                        color: i < activeBars
                            ? KnowlyColors.action
                            : KnowlyColors.softBlue,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    );
                  }),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildEmptyState() {
    return SizedBox(
      width: double.infinity,
      height: 48,
      child: OutlinedButton.icon(
        onPressed: widget.onRecordAudio,
        icon: const Icon(Icons.mic_none_rounded),
        label: const Text('Enregistrer mon explication'),
      ),
    );
  }

  String _formatDuration(int totalSeconds) {
    final minutes = (totalSeconds ~/ 60).toString().padLeft(2, '0');
    final seconds = (totalSeconds % 60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }
}
