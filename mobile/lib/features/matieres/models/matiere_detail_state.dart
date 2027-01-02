import 'package:material_ui/material_ui.dart';

class DossierIllustration {
  DossierIllustration._();

  static const String defaultAsset = 'assets/illustrations/tableau.svg';

  static String assetFor(String categoryName) {
    final normalized = _normalize(categoryName);
    if (normalized.contains('espace') || normalized.contains('vectoriel')) {
      return 'assets/illustrations/dossier-espaces-vectoriels.svg';
    }
    if (normalized.contains('application') || normalized.contains('lineaire')) {
      return 'assets/illustrations/dossier-applications-lineaires.svg';
    }
    if (normalized.contains('matrice')) {
      return 'assets/illustrations/dossier-matrices.svg';
    }
    if (normalized.contains('valeur') || normalized.contains('propre')) {
      return 'assets/illustrations/dossier-valeurs-propres.svg';
    }
    return defaultAsset;
  }

  static Color bgColorFor(String categoryName) {
    final normalized = _normalize(categoryName);
    if (normalized.contains('espace') || normalized.contains('vectoriel')) {
      return const Color(0xFFFFE6DD);
    }
    if (normalized.contains('application') || normalized.contains('lineaire')) {
      return const Color(0xFFEAE6FF);
    }
    if (normalized.contains('matrice')) {
      return const Color(0xFFFFF3C4);
    }
    if (normalized.contains('valeur') || normalized.contains('propre')) {
      return const Color(0xFFDDF7EE);
    }
    return const Color(0xFFDDF5FF);
  }

  static String _normalize(String input) {
    return input
        .toLowerCase()
        .replaceAll(RegExp(r'[àáâãäå]'), 'a')
        .replaceAll(RegExp(r'[èéêë]'), 'e')
        .replaceAll(RegExp(r'[ìíîï]'), 'i')
        .replaceAll(RegExp(r'[òóôõö]'), 'o')
        .replaceAll(RegExp(r'[ùúûü]'), 'u')
        .replaceAll('ç', 'c');
  }
}

class NotionSummary {
  NotionSummary({
    required this.id,
    required this.title,
    required this.mastery,
    required this.dossierName,
    String? illustrationAsset,
    this.isReviewed = true,
  }) : illustrationAsset =
           illustrationAsset ?? DossierIllustration.assetFor(dossierName);

  final String id;
  final String title;
  final int mastery;
  final String dossierName;
  final String illustrationAsset;
  final bool isReviewed;

  bool get needsWork => !isReviewed || mastery < 80;
}

class DossierSummary {
  DossierSummary({
    required this.id,
    required this.name,
    required this.mastery,
    required this.notions,
    String? illustrationAsset,
  }) : illustrationAsset =
           illustrationAsset ?? DossierIllustration.assetFor(name);

  final String id;
  final String name;
  final int? mastery;
  final List<NotionSummary> notions;
  final String illustrationAsset;
}

class MatiereSummary {
  const MatiereSummary({
    required this.id,
    required this.name,
    required this.mastery,
    required this.totalNotions,
    required this.toWorkCount,
    this.streakDays = 0,
  });

  final String id;
  final String name;
  final int? mastery;
  final int totalNotions;
  final int toWorkCount;
  final int streakDays;
}

class MatiereDetailState {
  const MatiereDetailState({
    required this.matiere,
    required this.dossiers,
    this.weakestNotionId,
  });

  factory MatiereDetailState.mock() => MatiereDetailState(
    matiere: const MatiereSummary(
      id: 'uuid-m1',
      name: 'Algèbre linéaire',
      mastery: 85,
      totalNotions: 12,
      toWorkCount: 2,
      streakDays: 6,
    ),
    weakestNotionId: 'uuid-n12',
    dossiers: [
      DossierSummary(
        id: 'uuid-d1',
        name: 'Espaces vectoriels',
        mastery: 90,
        notions: [
          NotionSummary(
            id: 'uuid-n1',
            title: 'Définition et axiomes',
            mastery: 96,
            dossierName: 'Espaces vectoriels',
          ),
          NotionSummary(
            id: 'uuid-n2',
            title: 'Sous-espaces vectoriels',
            mastery: 94,
            dossierName: 'Espaces vectoriels',
          ),
          NotionSummary(
            id: 'uuid-n3',
            title: 'Familles libres',
            mastery: 88,
            dossierName: 'Espaces vectoriels',
          ),
          NotionSummary(
            id: 'uuid-n4',
            title: 'Bases et dimension',
            mastery: 82,
            dossierName: 'Espaces vectoriels',
          ),
        ],
      ),
      DossierSummary(
        id: 'uuid-d2',
        name: 'Applications linéaires',
        mastery: 88,
        notions: [
          NotionSummary(
            id: 'uuid-n5',
            title: 'Noyau et image',
            mastery: 90,
            dossierName: 'Applications linéaires',
          ),
          NotionSummary(
            id: 'uuid-n6',
            title: 'Théorème du rang',
            mastery: 88,
            dossierName: 'Applications linéaires',
          ),
          NotionSummary(
            id: 'uuid-n7',
            title: 'Matrice associée',
            mastery: 86,
            dossierName: 'Applications linéaires',
          ),
        ],
      ),
      DossierSummary(
        id: 'uuid-d3',
        name: 'Matrices',
        mastery: 86,
        notions: [
          NotionSummary(
            id: 'uuid-n8',
            title: 'Pivot de Gauss',
            mastery: 92,
            dossierName: 'Matrices',
          ),
          NotionSummary(
            id: 'uuid-n9',
            title: 'Inversion de matrice',
            mastery: 84,
            dossierName: 'Matrices',
          ),
          NotionSummary(
            id: 'uuid-n10',
            title: 'Déterminant',
            mastery: 82,
            dossierName: 'Matrices',
          ),
        ],
      ),
      DossierSummary(
        id: 'uuid-d4',
        name: 'Valeurs propres',
        mastery: 70,
        notions: [
          NotionSummary(
            id: 'uuid-n11',
            title: 'Valeurs et vecteurs propres',
            mastery: 78,
            dossierName: 'Valeurs propres',
          ),
          NotionSummary(
            id: 'uuid-n12',
            title: 'Diagonalisation',
            mastery: 62,
            dossierName: 'Valeurs propres',
          ),
        ],
      ),
    ],
  );

  final MatiereSummary matiere;
  final List<DossierSummary> dossiers;
  final String? weakestNotionId;
}
