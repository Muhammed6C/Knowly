import 'dart:ui';

import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';

class BoardPhotoCard extends StatelessWidget {
  const BoardPhotoCard({
    super.key,
    required this.hasPhoto,
    required this.tableauAnalyse,
    this.caption = 'Capture tableau · Algèbre linéaire',
    this.onAddPhoto,
  });

  final bool hasPhoto;
  final bool tableauAnalyse;
  final String caption;
  final VoidCallback? onAddPhoto;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: KnowlyColors.card,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: KnowlyColors.softBlue),
        boxShadow: KnowlyShadows.card,
      ),
      padding: const EdgeInsets.all(6),
      child: hasPhoto ? _buildPhotoView(context) : _buildEmptyState(),
    );
  }

  Widget _buildPhotoView(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(15),
      child: SizedBox(
        height: 140,
        width: double.infinity,
        child: Stack(
          fit: StackFit.expand,
          children: [
            _ChalkboardPreview(isCompact: true),
            if (tableauAnalyse)
              Positioned(
                top: 10,
                left: 10,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: KnowlyColors.card.withValues(alpha: 0.90),
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: const [
                          BoxShadow(
                            color: Color(0x14000000),
                            blurRadius: 6,
                            offset: Offset(0, 2),
                          ),
                        ],
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.auto_awesome,
                            size: 13,
                            color: KnowlyColors.action,
                          ),
                          SizedBox(width: 5),
                          Text(
                            'Tableau analysé',
                            style: TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w800,
                              color: KnowlyColors.textPrimary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            Positioned(
              bottom: 6,
              right: 6,
              child: ClipOval(
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
                  child: Material(
                    color: KnowlyColors.textPrimary.withValues(alpha: 0.65),
                    shape: const CircleBorder(),
                    child: InkWell(
                      onTap: () => _showFullScreen(context),
                      customBorder: const CircleBorder(),
                      child: const SizedBox(
                        width: 48,
                        height: 48,
                        child: Icon(
                          Icons.open_in_full_rounded,
                          color: Colors.white,
                          size: 18,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return InkWell(
      onTap: onAddPhoto,
      borderRadius: BorderRadius.circular(15),
      child: Container(
        height: 112,
        width: double.infinity,
        decoration: BoxDecoration(
          color: KnowlyColors.softBlue.withValues(alpha: 0.5),
          borderRadius: BorderRadius.circular(15),
        ),
        child: const Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.add_a_photo_outlined, color: KnowlyColors.action),
            SizedBox(height: 8),
            Text(
              'Ajouter une photo du tableau',
              style: TextStyle(
                fontWeight: FontWeight.w800,
                color: KnowlyColors.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showFullScreen(BuildContext context) {
    showGeneralDialog<void>(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'Fermer la photo du tableau',
      barrierColor: Colors.transparent,
      transitionDuration: const Duration(milliseconds: 220),
      pageBuilder: (ctx, animation, secondaryAnimation) {
        return _BlurredPhotoModal(
          caption: caption,
          onClose: () => Navigator.of(ctx).pop(),
        );
      },
      transitionBuilder: (ctx, animation, secondaryAnimation, child) {
        final curved = CurvedAnimation(
          parent: animation,
          curve: Curves.easeOutCubic,
        );
        return FadeTransition(
          opacity: curved,
          child: ScaleTransition(
            scale: Tween<double>(begin: 0.94, end: 1.0).animate(curved),
            child: child,
          ),
        );
      },
    );
  }
}

class _BlurredPhotoModal extends StatelessWidget {
  const _BlurredPhotoModal({
    required this.caption,
    required this.onClose,
  });

  final String caption;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: Stack(
        fit: StackFit.expand,
        children: [
          GestureDetector(
            onTap: onClose,
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
              child: Container(
                color: KnowlyColors.textPrimary.withValues(alpha: 0.45),
              ),
            ),
          ),
          SafeArea(
            child: Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: KnowlyColors.card,
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: KnowlyShadows.dock,
                  ),
                  padding: const EdgeInsets.all(10),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(
                          left: 8,
                          right: 2,
                          top: 2,
                          bottom: 8,
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                caption,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w800,
                                  color: KnowlyColors.textPrimary,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Material(
                              color: KnowlyColors.softBlue,
                              shape: const CircleBorder(),
                              child: InkWell(
                                onTap: onClose,
                                customBorder: const CircleBorder(),
                                child: const SizedBox(
                                  width: 48,
                                  height: 48,
                                  child: Icon(
                                    Icons.close_rounded,
                                    size: 18,
                                    color: KnowlyColors.textPrimary,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(16),
                        child: SizedBox(
                          width: double.infinity,
                          height: 360,
                          child: InteractiveViewer(
                            minScale: 1.0,
                            maxScale: 3.0,
                            child: _ChalkboardPreview(isCompact: false),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ChalkboardPreview extends StatelessWidget {
  const _ChalkboardPreview({required this.isCompact});

  final bool isCompact;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF1F2A37),
            Color(0xFF111827),
            Color(0xFF0B1120),
          ],
        ),
      ),
      padding: EdgeInsets.all(isCompact ? 16 : 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            'Valeurs & Vecteurs propres',
            style: TextStyle(
              color: const Color(0xFF83D8F7),
              fontSize: isCompact ? 13 : 17,
              fontWeight: FontWeight.w800,
            ),
          ),
          SizedBox(height: isCompact ? 8 : 16),
          Text(
            'det(A − λI) = 0',
            style: TextStyle(
              color: const Color(0xFFF8FAFC),
              fontSize: isCompact ? 16 : 22,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'A·v = λ·v   avec   v ≠ 0',
            style: TextStyle(
              color: const Color(0xFFCBD5E1),
              fontSize: isCompact ? 13 : 16,
              fontWeight: FontWeight.w600,
            ),
          ),
          if (!isCompact) ...[
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                border: Border.all(
                  color: const Color(0xFF334155),
                ),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Text(
                '• Polynôme caractéristique : P(λ) = det(A − λI)\n'
                '• Invariance par changement de base\n'
                '• Multiplicité algébrique ≥ multiplicité géométrique',
                style: TextStyle(
                  color: Color(0xFFE2E8F0),
                  fontSize: 13.5,
                  height: 1.5,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
