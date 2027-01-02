import 'dart:ui';

import 'package:material_ui/material_ui.dart';

import 'app_theme.dart';

class GlassSurface extends StatelessWidget {
  const GlassSurface({
    super.key,
    required this.child,
    this.borderRadius = 24,
    this.padding,
    this.blurSigma = 22,
  });

  final Widget child;
  final double borderRadius;
  final EdgeInsetsGeometry? padding;
  final double blurSigma;

  @override
  Widget build(BuildContext context) {
    final reduceEffects = MediaQuery.disableAnimationsOf(context);
    final radius = BorderRadius.circular(borderRadius);

    final decoration = BoxDecoration(
      borderRadius: radius,
      gradient: reduceEffects
          ? null
          : LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Colors.white.withValues(alpha: 0.78),
                Colors.white.withValues(alpha: 0.46),
              ],
            ),
      color: reduceEffects ? Colors.white.withValues(alpha: 0.94) : null,
      border: Border.all(
        color: Colors.white.withValues(alpha: 0.90),
        width: 1,
      ),
      boxShadow: KnowlyShadows.dock,
    );

    final content = Container(
      decoration: decoration,
      padding: padding,
      child: child,
    );

    if (reduceEffects) {
      return ClipRRect(
        borderRadius: radius,
        child: content,
      );
    }

    return ClipRRect(
      borderRadius: radius,
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: blurSigma, sigmaY: blurSigma),
        child: content,
      ),
    );
  }
}
