import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/article_panier.dart';
import '../models/vetement.dart';

class PanierService {
  final FirebaseFirestore _baseDeDonnees =
      FirebaseFirestore.instance;

  final FirebaseAuth _authentification =
      FirebaseAuth.instance;

  CollectionReference<Map<String, dynamic>> get _collectionPanier {
    return _baseDeDonnees.collection('panier');
  }

  String? get _utilisateurId {
    return _authentification.currentUser?.uid;
  }

  Future<void> ajouterAuPanier(Vetement vetement) async {
    final utilisateurId = _utilisateurId;

    if (utilisateurId == null) {
      throw Exception('Aucun utilisateur connecté.');
    }

    final resultat = await _collectionPanier
        .where('utilisateurId', isEqualTo: utilisateurId)
        .where('vetementId', isEqualTo: vetement.id)
        .get();

    if (resultat.docs.isNotEmpty) {
      final document = resultat.docs.first;

      final quantiteActuelle =
          (document.data()['quantite'] ?? 1) as int;

      await document.reference.update({
        'quantite': quantiteActuelle + 1,
      });
    } else {
      final article = ArticlePanier(
        id: '',
        vetementId: vetement.id,
        titre: vetement.titre,
        taille: vetement.taille,
        prix: vetement.prix,
        imageUrl: vetement.imageUrl,
        quantite: 1,
        utilisateurId: utilisateurId,
      );

      await _collectionPanier.add(article.toFirestore());
    }
  }

  Stream<List<ArticlePanier>> obtenirArticles() {
    final utilisateurId = _utilisateurId;

    if (utilisateurId == null) {
      return Stream.value([]);
    }

    return _collectionPanier
        .where('utilisateurId', isEqualTo: utilisateurId)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((document) {
        return ArticlePanier.fromFirestore(
          document.id,
          document.data(),
        );
      }).toList();
    });
  }

  Future<void> modifierQuantite(
    String articleId,
    int nouvelleQuantite,
  ) async {
    if (nouvelleQuantite <= 0) {
      await supprimerArticle(articleId);
      return;
    }

    await _collectionPanier.doc(articleId).update({
      'quantite': nouvelleQuantite,
    });
  }

  Future<void> supprimerArticle(String articleId) async {
    await _collectionPanier.doc(articleId).delete();
  }
}
