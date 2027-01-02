import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';
import '../../feynman/screens/feynman_notion_screen.dart';
import '../models/matiere_detail_state.dart';
import '../widgets/add_notion_sheet.dart';
import '../widgets/dossier_section.dart';
import '../widgets/glass_action_dock.dart';
import '../widgets/glass_header.dart';
import '../widgets/mastery_summary_card.dart';
import '../widgets/notion_filter_bar.dart';

class MatiereDetailScreen extends StatefulWidget {
  const MatiereDetailScreen({
    super.key,
    this.state,
    this.isLoading = false,
    this.onOpenNotion,
  });

  final MatiereDetailState? state;
  final bool isLoading;
  final ValueChanged<String>? onOpenNotion;

  @override
  State<MatiereDetailScreen> createState() => _MatiereDetailScreenState();
}

class _MatiereDetailScreenState extends State<MatiereDetailScreen> {
  NotionFilterMode _filter = NotionFilterMode.all;
  bool _isSearching = false;
  String _searchQuery = '';
  String? _expandedDossierId;
  bool _isNavigating = false;
  late MatiereDetailState _data;

  @override
  void initState() {
    super.initState();
    _data = widget.state ?? MatiereDetailState.mock();
    if (_data.dossiers.isNotEmpty) {
      _expandedDossierId = _data.dossiers.first.id;
    }
  }

  @override
  void didUpdateWidget(covariant MatiereDetailScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.state != oldWidget.state && widget.state != null) {
      _data = widget.state!;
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
            illustrationAsset: dossier.illustrationAsset,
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

  Future<void> _openAddNotionSheet() async {
    final categories = _data.dossiers.map((d) => d.name).toList();
    final result = await showModalBottomSheet<AddNotionResult>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => AddNotionSheet(categories: categories),
    );
    if (result == null || !mounted) return;

    final newId = 'local-${DateTime.now().microsecondsSinceEpoch}';
    final newNotion = NotionSummary(
      id: newId,
      title: result.title,
      mastery: 0,
      dossierName: result.dossierName,
      isReviewed: false,
    );

    final updatedDossiers = <DossierSummary>[];
    String? targetDossierId;

    for (final d in _data.dossiers) {
      if (d.name.toLowerCase() == result.dossierName.toLowerCase()) {
        targetDossierId = d.id;
        final notions = [...d.notions, newNotion];
        final avg = _averageMastery(notions);
        updatedDossiers.add(
          DossierSummary(
            id: d.id,
            name: d.name,
            mastery: avg,
            illustrationAsset: d.illustrationAsset,
            notions: notions,
          ),
        );
      } else {
        updatedDossiers.add(d);
      }
    }

    if (targetDossierId == null) {
      targetDossierId = 'dossier-${DateTime.now().microsecondsSinceEpoch}';
      updatedDossiers.add(
        DossierSummary(
          id: targetDossierId,
          name: result.dossierName,
          mastery: 0,
          notions: [newNotion],
        ),
      );
    }

    final allNotions = updatedDossiers.expand((d) => d.notions).toList();
    final toWork = allNotions.where((n) => n.needsWork).length;

    setState(() {
      _data = MatiereDetailState(
        matiere: MatiereSummary(
          id: _data.matiere.id,
          name: _data.matiere.name,
          mastery: _averageMastery(allNotions),
          totalNotions: allNotions.length,
          toWorkCount: toWork,
          streakDays: _data.matiere.streakDays,
        ),
        dossiers: updatedDossiers,
        weakestNotionId: _data.weakestNotionId ?? newId,
      );
      _expandedDossierId = targetDossierId;
    });
  }

  int? _averageMastery(List<NotionSummary> notions) {
    if (notions.isEmpty) return null;
    final sum = notions.fold<int>(0, (acc, n) => acc + n.mastery);
    return (sum / notions.length).round();
  }

  @override
  Widget build(BuildContext context) {
    final data = _data;
    final visibleDossiers = _filteredDossiers;
    final showWeakest =
        data.weakestNotionId != null && data.matiere.toWorkCount > 0;
    final headerTopOffset = _isSearching ? 148.0 : 88.0;

    return Scaffold(
      backgroundColor: KnowlyColors.background,
      body: Stack(
        children: [
          const _AmbientBackground(),
          SafeArea(
            bottom: false,
            child: ScrollConfiguration(
              behavior: ScrollConfiguration.of(context)
                  .copyWith(scrollbars: false),
              child: widget.isLoading
                  ? _SkeletonBody(topOffset: headerTopOffset)
                  : ListView(
                      padding: EdgeInsets.fromLTRB(20, headerTopOffset, 20, 96),
                      children: [
                        MasterySummaryCard(
                          mastery: data.matiere.mastery,
                          toWorkCount: data.matiere.toWorkCount,
                          streakDays: data.matiere.streakDays,
                        ),
                        const SizedBox(height: 16),
                        NotionFilterBar(
                          mode: _filter,
                          totalCount: data.matiere.totalNotions,
                          toWorkCount: data.matiere.toWorkCount,
                          onChanged: (mode) => setState(() => _filter = mode),
                        ),
                        const SizedBox(height: 16),
                        AnimatedSwitcher(
                          duration: const Duration(milliseconds: 220),
                          child: data.matiere.totalNotions == 0
                              ? _EmptyStateCard(
                                  key: const ValueKey('empty'),
                                  imageAsset: 'assets/illustrations/chouette-endormie.png',
                                  message: 'Aucune notion pour le moment',
                                  actionLabel: 'Ajouter une notion',
                                  onAction: _openAddNotionSheet,
                                )
                              : visibleDossiers.isEmpty
                              ? _EmptyStateCard(
                                  key: const ValueKey('no-match'),
                                  imageAsset:
                                      'assets/illustrations/chouette.png',
                                  message: _searchQuery.trim().isNotEmpty
                                      ? 'Aucune notion trouvée'
                                      : 'Tout est maîtrisé',
                                )
                              : Column(
                                  key: const ValueKey('list'),
                                  children: [
                                    for (final dossier in visibleDossiers) ...[
                                      DossierSection(
                                        dossier: dossier,
                                        isExpanded:
                                            _isSearching ||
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
          if (!widget.isLoading)
            Positioned(
              left: showWeakest ? 20 : null,
              right: 20,
              bottom: 16,
              child: SafeArea(
                top: false,
                child: GlassActionDock(
                  showWeakestButton: showWeakest,
                  onWeakestPressed: () =>
                      _handleOpenNotion(data.weakestNotionId!),
                  onAddPressed: _openAddNotionSheet,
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

class _SkeletonBody extends StatelessWidget {
  const _SkeletonBody({required this.topOffset});

  final double topOffset;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: EdgeInsets.fromLTRB(20, topOffset, 20, 24),
      children: [
        _SkeletonBox(height: 124, radius: 24),
        const SizedBox(height: 16),
        _SkeletonBox(height: 56, radius: 28),
        const SizedBox(height: 16),
        for (var i = 0; i < 4; i++) ...[
          _SkeletonBox(height: 76, radius: 22),
          const SizedBox(height: 12),
        ],
      ],
    );
  }
}

class _SkeletonBox extends StatelessWidget {
  const _SkeletonBox({required this.height, required this.radius});

  final double height;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.72),
        borderRadius: BorderRadius.circular(radius),
      ),
    );
  }
}

class _EmptyStateCard extends StatelessWidget {
  const _EmptyStateCard({
    super.key,
    required this.imageAsset,
    required this.message,
    this.actionLabel,
    this.onAction,
  });

  final String imageAsset;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: KnowlyColors.card.withValues(alpha: 0.94),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: Colors.white),
        boxShadow: KnowlyShadows.card,
      ),
      child: Column(
        children: [
          Image.asset(imageAsset, width: 76, height: 76, fit: BoxFit.contain),
          const SizedBox(height: 12),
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
            const SizedBox(height: 14),
            ElevatedButton(
              onPressed: onAction,
              style: ElevatedButton.styleFrom(
                backgroundColor: KnowlyColors.coral,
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
