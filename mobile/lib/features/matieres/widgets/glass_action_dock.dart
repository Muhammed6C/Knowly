import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/theme/glass_surface.dart';

class GlassActionDock extends StatelessWidget {
  const GlassActionDock({
    super.key,
    required this.showWeakestButton,
    required this.onWeakestPressed,
    required this.onAddPressed,
  });

  final bool showWeakestButton;
  final VoidCallback onWeakestPressed;
  final VoidCallback onAddPressed;

  @override
  Widget build(BuildContext context) {
    return GlassSurface(
      borderRadius: 32,
      padding: const EdgeInsets.all(6),
      child: Row(
        mainAxisSize: showWeakestButton ? MainAxisSize.max : MainAxisSize.min,
        children: [
          if (showWeakestButton) ...[
            Expanded(
              child: SizedBox(
                height: 48,
                child: ElevatedButton(
                  onPressed: onWeakestPressed,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: KnowlyColors.coral,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(26),
                    ),
                  ),
                  child: const Text(
                    'Travailler la plus faible',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
          ],
          Material(
            color: KnowlyColors.textPrimary,
            shape: const CircleBorder(),
            child: InkWell(
              onTap: onAddPressed,
              customBorder: const CircleBorder(),
              child: const Tooltip(
                message: 'Ajouter une notion',
                child: SizedBox(
                  width: 48,
                  height: 48,
                  child: Icon(Icons.add_rounded, color: Colors.white, size: 24),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
