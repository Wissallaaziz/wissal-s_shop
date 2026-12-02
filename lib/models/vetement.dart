class Vetement {
  final String id;
  final String titre;
  final String categorie;
  final String taille;
  final String marque;
  final double prix;
  final String imageUrl;

  Vetement({
    required this.id,
    required this.titre,
    required this.categorie,
    required this.taille,
    required this.marque,
    required this.prix,
    required this.imageUrl,
  });

 
  factory Vetement.fromFirestore(
    String id,
    Map<String, dynamic> donnees,
  ) {
    return Vetement(
      id: id,
      titre: donnees['titre'] ?? '',
      categorie: donnees['categorie'] ?? '',
      taille: donnees['taille'] ?? '',
      marque: donnees['marque'] ?? '',
      prix: (donnees['prix'] ?? 0).toDouble(),
      imageUrl: donnees['imageUrl'] ?? '',
    );
  }

 
  Map<String, dynamic> toFirestore() {
    return {
      'titre': titre,
      'categorie': categorie,
      'taille': taille,
      'marque': marque,
      'prix': prix,
      'imageUrl': imageUrl,
    };
  }
}
