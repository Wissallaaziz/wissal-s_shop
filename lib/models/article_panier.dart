class ArticlePanier {
  final String id;
  final String vetementId;
  final String titre;
  final String taille;
  final double prix;
  final String imageUrl;
  final int quantite;
  final String utilisateurId;

  ArticlePanier({
    required this.id,
    required this.vetementId,
    required this.titre,
    required this.taille,
    required this.prix,
    required this.imageUrl,
    required this.quantite,
    required this.utilisateurId,
  });

  factory ArticlePanier.fromFirestore(
    String id,
    Map<String, dynamic> donnees,
  ) {
    return ArticlePanier(
      id: id,
      vetementId: donnees['vetementId'] ?? '',
      titre: donnees['titre'] ?? '',
      taille: donnees['taille'] ?? '',
      prix: (donnees['prix'] ?? 0).toDouble(),
      imageUrl: donnees['imageUrl'] ?? '',
      quantite: donnees['quantite'] ?? 1,
      utilisateurId: donnees['utilisateurId'] ?? '',
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'vetementId': vetementId,
      'titre': titre,
      'taille': taille,
      'prix': prix,
      'imageUrl': imageUrl,
      'quantite': quantite,
      'utilisateurId': utilisateurId,
    };
  }
}
