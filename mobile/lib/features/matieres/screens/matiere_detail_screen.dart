import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';
import '../../feynman/screens/feynman_notion_screen.dart';
import '../models/matiere_detail_state.dart';
import '../widgets/dossier_section.dart';
import '../widgets/glass_action_dock.dart';
import '../widgets/glass_header.dart';
import '../widgets/mastery_summary_card.dart';
import '../widgets/notion_filter_bar.dart';

class MatiereDetailScreen extends StatefulWidget {
  const MatiereDetailScreen({
    super.key,
    this.state,
    this.onOpenNotion,
    this.onAddNotion,
  });

  final MatiereDetailState? state;
  final ValueChanged<String>? onOpenNotion;
  final VoidCallback? onAddNotion;

  @override
  State<MatiereDetailScreen> createState() => _MatiereDetailScreenState();
}

class _MatiereDetailScreenState extends State<MatiereDetailScreen> {
  NotionFilterMode _filter = NotionFilterMode.all;
  bool _isSearching = false;
  String _searchQuery = '';
  String? _expandedDossierId;
  bool _isNavigating = false;

  MatiereDetailState get _data => widget.state ?? MatiereDetailState.mock();

  @override
  void initState() {
    super.initState();
    final dossiers = _data.dossiers;
    if (dossiers.isNotEmpty) {
      _expandedDossierId = dossiers.first.id;
    }
  }

  List<DossierSummary> get _filteredDossiers {
    final query = _searchQuery.trim().toLowerCase();
    final results = <DossierSummary>[];

    for (final dossier in _data.dossiers) {
      final matchingNotions = dossier.notions.where((n) {
        if (_filter == NotionFilterMode.toWork && !n.needsWork) {
          return false;
        }
        if (query.isNotEmpty && !n.title.toLowerCase().contains(query)) {
          return false;
        }
        return true;
      }).toList();

      if (matchingNotions.isNotEmpty) {
        results.add(
          DossierSummary(
            id: dossier.id,
            name: dossier.name,
            mastery: dossier.mastery,
            notions: matchingNotions,
          ),
        );
      }
    }

    return results;
  }

  Future<void> _handleOpenNotion(String notionId) async {
    if (_isNavigating) return;
    _isNavigating = true;

    try {
      if (widget.onOpenNotion != null) {
        widget.onOpenNotion!(notionId);
      } else {
        await Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => FeynmanNotionScreen(notionId: notionId),
          ),
        );
      }
    } finally {
      if (mounted) _isNavigating = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final data = _data;
    final visibleDossiers = _filteredDossiers;
    final showWeakestDock =
        data.weakestNotionId != null && data.matiere.toWorkCount > 0;
    final headerTopOffset = _isSearching ? 148.0 : 88.0;
    final bottomPadding = showWeakestDock ? 96.0 : 24.0;

    return Scaffold(
      backgroundColor: KnowlyColors.background,
      body: Stack(
        children: [
          const _AmbientBackground(),
          SafeArea(
            bottom: false,
            child: ScrollConfiguration(
              behavior: ScrollConfiguration.of(context).copyWith(
                scrollbars: false,
              ),
              child: ListView(
                padding: EdgeInsets.fromLTRB(
                  20,
                  headerTopOffset,
                  20,
                  bottomPadding,
                ),
                children: [
                  MasterySummaryCard(
                    mastery: data.matiere.mastery,
                    toWorkCount: data.matiere.toWorkCount,
                  ),
                  const SizedBox(height: 16),
                  NotionFilterBar(
                    mode: _filter,
                    totalCount: data.matiere.totalNotions,
                    toWorkCount: data.matiere.toWorkCount,
                    onChanged: (mode) => setState(() => _filter = mode),
                  ),
                  const SizedBox(height: 16),
                  if (data.matiere.totalNotions == 0)
                    _EmptyStateCard(
                      message: 'Aucune notion pour le moment',
                      actionLabel: 'Ajouter une notion',
                      onAction: widget.onAddNotion,
                    )
                  else if (visibleDossiers.isEmpty)
                    _EmptyStateCard(
                      message: _searchQuery.trim().isNotEmpty
                          ? 'Aucune notion trouvée'
                          : 'Tout est maîtrisé',
                    )
                  else
                    for (final dossier in visibleDossiers) ...[
                      DossierSection(
                        dossier: dossier,
                        isExpanded: _isSearching ||
                            _expandedDossierId == dossier.id,
                        onToggle: () {
                          setState(() {
                            _expandedDossierId =
                                _expandedDossierId == dossier.id
                                    ? null
                                    : dossier.id;
                          });
                        },
                        onNotionTap: _handleOpenNotion,
                      ),
                      const SizedBox(height: 12),
                    ],
                ],
              ),
            ),
          ),
          SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
              child: GlassHeader(
                title: data.matiere.name,
                dossierCount: data.dossiers.length,
                notionCount: data.matiere.totalNotions,
                isSearching: _isSearching,
                searchQuery: _searchQuery,
                onToggleSearch: () {
                  setState(() {
                    _isSearching = !_isSearching;
                    if (!_isSearching) _searchQuery = '';
                  });
                },
                onSearchChanged: (value) =>
                    setState(() => _searchQuery = value),
              ),
            ),
          ),
          if (showWeakestDock)
            Positioned(
              left: 20,
              right: 20,
              bottom: 16,
              child: SafeArea(
                top: false,
                child: GlassActionDock(
                  onPressed: () => _handleOpenNotion(data.weakestNotionId!),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _AmbientBackground extends StatelessWidget {
  const _AmbientBackground();

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Stack(
        children: [
          Positioned(
            top: -80,
            left: -60,
            child: Container(
              width: 240,
              height: 240,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: KnowlyColors.skyAccent.withValues(alpha: 0.28),
              ),
            ),
          ),
          Positioned(
            top: 220,
            right: -80,
            child: Container(
              width: 260,
              height: 260,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: KnowlyColors.aiCard.withValues(alpha: 0.35),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyStateCard extends StatelessWidget {
  const _EmptyStateCard({
    required this.message,
    this.actionLabel,
    this.onAction,
  });

  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: KnowlyColors.card.withValues(alpha: 0.94),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: Colors.white),
        boxShadow: KnowlyShadows.card,
      ),
      child: Column(
        children: [
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w800,
              color: KnowlyColors.textPrimary,
            ),
          ),
          if (actionLabel != null) ...[
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: onAction ?? () {},
              style: ElevatedButton.styleFrom(
                backgroundColor: KnowlyColors.textPrimary,
                foregroundColor: Colors.white,
                minimumSize: const Size(48, 48),
              ),
              child: Text(actionLabel!),
            ),
          ],
        ],
      ),
    );
  }
}
