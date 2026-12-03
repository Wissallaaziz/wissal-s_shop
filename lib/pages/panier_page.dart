import 'package:flutter/material.dart';

import '../models/article_panier.dart';
import '../services/panier_service.dart';

class PanierPage extends StatelessWidget {
  const PanierPage({super.key});

  @override
  Widget build(BuildContext context) {
    final service = PanierService();

    return StreamBuilder<List<ArticlePanier>>(
      stream: service.obtenirArticles(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: CircularProgressIndicator(
              color: Color(0xFF22201E),
            ),
          );
        }

        if (snapshot.hasError) {
          return const Center(
            child: Text(
              'Une erreur est survenue lors du chargement du panier.',
            ),
          );
        }

        final articles = snapshot.data ?? [];

        if (articles.isEmpty) {
          return const Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.shopping_bag_outlined,
                  size: 65,
                  color: Colors.black38,
                ),
                SizedBox(height: 16),
                Text(
                  'Votre panier est vide',
                  style: TextStyle(
                    fontSize: 18,
                    color: Color(0xFF22201E),
                  ),
                ),
              ],
            ),
          );
        }

        final total = articles.fold<double>(
          0,
          (somme, article) =>
              somme + article.prix * article.quantite,
        );

        return Column(
          children: [
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: articles.length,
                itemBuilder: (context, index) {
                  final article = articles[index];

                  return Container(
                    margin: const EdgeInsets.only(bottom: 14),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: article.imageUrl.isNotEmpty
                              ? Image.network(
                                  article.imageUrl,
                                  width: 85,
                                  height: 100,
                                  fit: BoxFit.cover,
                                  errorBuilder:
                                      (context, error, stackTrace) {
                                    return _imageIndisponible();
                                  },
                                )
                              : _imageIndisponible(),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment:
                                CrossAxisAlignment.start,
                            children: [
                              Text(
                                article.titre,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 15,
                                ),
                              ),
                              const SizedBox(height: 5),
                              Text(
                                'Taille : ${article.taille}',
                                style: const TextStyle(
                                  color: Colors.black54,
                                  fontSize: 13,
                                ),
                              ),
                              const SizedBox(height: 5),
                              Text(
                                '${article.prix.toStringAsFixed(2)} DH',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 14,
                                ),
                              ),
                              const SizedBox(height: 10),
                              Row(
                                children: [
                                  _boutonQuantite(
                                    icone: Icons.remove,
                                    action: () {
                                      service.modifierQuantite(
                                        article.id,
                                        article.quantite - 1,
                                      );
                                    },
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                    ),
                                    child: Text(
                                      '${article.quantite}',
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                  _boutonQuantite(
                                    icone: Icons.add,
                                    action: () {
                                      service.modifierQuantite(
                                        article.id,
                                        article.quantite + 1,
                                      );
                                    },
                                  ),
                                  const Spacer(),
                                  IconButton(
                                    onPressed: () {
                                      service.supprimerArticle(
                                        article.id,
                                      );
                                    },
                                    icon: const Icon(
                                      Icons.delete_outline,
                                      color: Colors.redAccent,
                                    ),
                                    tooltip: 'Supprimer',
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: const BoxDecoration(
                color: Colors.white,
                border: Border(
                  top: BorderSide(
                    color: Colors.black12,
                  ),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Total',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    '${total.toStringAsFixed(2)} DH',
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF22201E),
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _boutonQuantite({
    required IconData icone,
    required VoidCallback action,
  }) {
    return InkWell(
      onTap: action,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        width: 28,
        height: 28,
        decoration: BoxDecoration(
          border: Border.all(color: Colors.black26),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Icon(
          icone,
          size: 16,
          color: const Color(0xFF22201E),
        ),
      ),
    );
  }

  Widget _imageIndisponible() {
    return Container(
      width: 85,
      height: 100,
      color: Colors.white,
      child: const Icon(
        Icons.checkroom,
        size: 35,
        color: Colors.grey,
      ),
    );
  }
}
