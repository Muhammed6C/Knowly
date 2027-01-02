import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/theme/glass_surface.dart';

enum NotionFilterMode { all, toWork }

class NotionFilterBar extends StatelessWidget {
  const NotionFilterBar({
    super.key,
    required this.mode,
    required this.totalCount,
    required this.toWorkCount,
    required this.onChanged,
  });

  final NotionFilterMode mode;
  final int totalCount;
  final int toWorkCount;
  final ValueChanged<NotionFilterMode> onChanged;

  @override
  Widget build(BuildContext context) {
    return GlassSurface(
      borderRadius: 28,
      padding: const EdgeInsets.all(4),
      child: Row(
        children: [
          Expanded(
            child: _FilterTab(
              label: 'Toutes ($totalCount)',
              selected: mode == NotionFilterMode.all,
              onTap: () => onChanged(NotionFilterMode.all),
            ),
          ),
          const SizedBox(width: 4),
          Expanded(
            child: _FilterTab(
              label: 'À travailler ($toWorkCount)',
              selected: mode == NotionFilterMode.toWork,
              onTap: () => onChanged(NotionFilterMode.toWork),
            ),
          ),
        ],
      ),
    );
  }
}

class _FilterTab extends StatelessWidget {
  const _FilterTab({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      curve: Curves.easeOutCubic,
      decoration: BoxDecoration(
        color: selected ? KnowlyColors.textPrimary : Colors.transparent,
        borderRadius: BorderRadius.circular(24),
        border: selected
            ? const Border(
                bottom: BorderSide(color: KnowlyColors.coral, width: 3),
              )
            : null,
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(24),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(24),
          child: SizedBox(
            height: 48,
            child: Center(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w800,
                  color: selected ? Colors.white : KnowlyColors.textPrimary,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
