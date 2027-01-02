class NotionSummary {
  const NotionSummary({
    required this.id,
    required this.title,
    required this.mastery,
    this.isReviewed = true,
  });

  final String id;
  final String title;
  final int mastery;
  final bool isReviewed;

  bool get needsWork => !isReviewed || mastery < 80;
}

class DossierSummary {
  const DossierSummary({
    required this.id,
    required this.name,
    required this.mastery,
    required this.notions,
  });

  final String id;
  final String name;
  final int? mastery;
  final List<NotionSummary> notions;
}

class MatiereSummary {
  const MatiereSummary({
    required this.id,
    required this.name,
    required this.mastery,
    required this.totalNotions,
    required this.toWorkCount,
  });

  final String id;
  final String name;
  final int? mastery;
  final int totalNotions;
  final int toWorkCount;
}

class MatiereDetailState {
  const MatiereDetailState({
    required this.matiere,
    required this.dossiers,
    this.weakestNotionId,
  });

  factory MatiereDetailState.mock() => const MatiereDetailState(
        matiere: MatiereSummary(
          id: 'uuid-m1',
          name: 'Algèbre linéaire',
          mastery: 85,
          totalNotions: 12,
          toWorkCount: 2,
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
              ),
              NotionSummary(
                id: 'uuid-n2',
                title: 'Sous-espaces vectoriels',
                mastery: 94,
              ),
              NotionSummary(
                id: 'uuid-n3',
                title: 'Familles libres',
                mastery: 88,
              ),
              NotionSummary(
                id: 'uuid-n4',
                title: 'Bases et dimension',
                mastery: 82,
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
              ),
              NotionSummary(
                id: 'uuid-n6',
                title: 'Théorème du rang',
                mastery: 88,
              ),
              NotionSummary(
                id: 'uuid-n7',
                title: 'Matrice associée',
                mastery: 86,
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
              ),
              NotionSummary(
                id: 'uuid-n9',
                title: 'Inversion de matrice',
                mastery: 84,
              ),
              NotionSummary(
                id: 'uuid-n10',
                title: 'Déterminant',
                mastery: 82,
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
              ),
              NotionSummary(
                id: 'uuid-n12',
                title: 'Diagonalisation',
                mastery: 62,
              ),
            ],
          ),
        ],
      );

  final MatiereSummary matiere;
  final List<DossierSummary> dossiers;
  final String? weakestNotionId;
}
