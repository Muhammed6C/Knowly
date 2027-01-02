import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/theme/glass_surface.dart';

class GlassHeader extends StatelessWidget {
  const GlassHeader({
    super.key,
    required this.title,
    required this.dossierCount,
    required this.notionCount,
    required this.isSearching,
    required this.searchQuery,
    required this.onToggleSearch,
    required this.onSearchChanged,
    this.onBack,
  });

  final String title;
  final int dossierCount;
  final int notionCount;
  final bool isSearching;
  final String searchQuery;
  final VoidCallback onToggleSearch;
  final ValueChanged<String> onSearchChanged;
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    return GlassSurface(
      borderRadius: 28,
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              _CircleIconButton(
                icon: Icons.chevron_left_rounded,
                iconSize: 26,
                tooltip: 'Retour',
                onTap: onBack ?? () => Navigator.maybePop(context),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                        color: KnowlyColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 1),
                    Text(
                      '$dossierCount dossiers · $notionCount notions',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: KnowlyColors.textPrimary.withValues(alpha: 0.65),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              _CircleIconButton(
                icon: isSearching ? Icons.close_rounded : Icons.search_rounded,
                iconSize: 21,
                tooltip: isSearching ? 'Fermer la recherche' : 'Rechercher',
                onTap: onToggleSearch,
              ),
            ],
          ),
          if (isSearching) ...[
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: TextField(
                autofocus: true,
                onChanged: onSearchChanged,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: KnowlyColors.textPrimary,
                ),
                decoration: InputDecoration(
                  hintText: 'Rechercher une notion…',
                  hintStyle: TextStyle(
                    color: KnowlyColors.textPrimary.withValues(alpha: 0.45),
                  ),
                  filled: true,
                  fillColor: Colors.white.withValues(alpha: 0.85),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(18),
                    borderSide: BorderSide.none,
                  ),
                  prefixIcon: const Icon(
                    Icons.search_rounded,
                    size: 18,
                    color: KnowlyColors.action,
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _CircleIconButton extends StatelessWidget {
  const _CircleIconButton({
    required this.icon,
    required this.iconSize,
    required this.tooltip,
    required this.onTap,
  });

  final IconData icon;
  final double iconSize;
  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.92),
        shape: BoxShape.circle,
        boxShadow: const [
          BoxShadow(
            color: Color(0x12124F70),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        shape: const CircleBorder(),
        child: InkWell(
          onTap: onTap,
          customBorder: const CircleBorder(),
          child: Tooltip(
            message: tooltip,
            child: SizedBox(
              width: 48,
              height: 48,
              child: Icon(
                icon,
                size: iconSize,
                color: KnowlyColors.textPrimary,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
