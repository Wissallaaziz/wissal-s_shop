
import 'package:flutter/material.dart';
import '../models/vetement.dart';
import '../services/panier_service.dart';

class DetailVetementPage extends StatelessWidget {
  final Vetement vetement;
  final String role;

  const DetailVetementPage({
    super.key,
    required this.vetement,
    required this.role,
  });

  @override
  Widget build(BuildContext context) {
    const couleurFond = Color(0xFFF7F3ED);
    const couleurNoir = Color(0xFF22201E);

    return Scaffold(
      backgroundColor: couleurFond,
      appBar: AppBar(
        backgroundColor: couleurFond,
        elevation: 0,
        centerTitle: true,
        title: const Text(
          'Détail du vêtement',
          style: TextStyle(
            color: couleurNoir,
            fontSize: 21,
            fontFamily: 'serif',
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: vetement.imageUrl.isNotEmpty
                  ? Image.network(
                      vetement.imageUrl,
                      height: 350,
                      width: double.infinity,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return _imageIndisponible();
                      },
                    )
                  : _imageIndisponible(),
            ),

            const SizedBox(height: 24),

            Text(
              vetement.titre,
              style: const TextStyle(
                fontSize: 25,
                fontWeight: FontWeight.w600,
                color: couleurNoir,
              ),
            ),

            const SizedBox(height: 8),

            Text(
              vetement.marque,
              style: const TextStyle(
                fontSize: 16,
                color: Colors.black54,
              ),
            ),

            const SizedBox(height: 20),

            Text(
              '${vetement.prix.toStringAsFixed(2)} DH',
              style: const TextStyle(
                fontSize: 23,
                fontWeight: FontWeight.bold,
                color: couleurNoir,
              ),
            ),

            const SizedBox(height: 24),

            const Divider(),

            _construireInformation(
              'Catégorie',
              vetement.categorie,
            ),

            _construireInformation(
              'Taille',
              vetement.taille,
            ),

            _construireInformation(
              'Marque',
              vetement.marque,
            ),

            const SizedBox(height: 30),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () async {
                  try {
                    await PanierService().ajouterAuPanier(vetement);

                    if (!context.mounted) return;

                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text(
                          'Vêtement ajouté au panier.',
                        ),
                      ),
                    );
                  } catch (e) {
                    if (!context.mounted) return;

                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text(
                          'Impossible d’ajouter ce vêtement au panier.',
                        ),
                      ),
                    );
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: couleurNoir,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    vertical: 16,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child: const Text(
                  'Ajouter au panier',
                  style: TextStyle(fontSize: 16),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _construireInformation(
    String titre,
    String valeur,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          SizedBox(
            width: 110,
            child: Text(
              titre,
              style: const TextStyle(
                fontSize: 15,
                color: Colors.black54,
              ),
            ),
          ),
          Expanded(
            child: Text(
              valeur,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _imageIndisponible() {
    return Container(
      height: 350,
      width: double.infinity,
      color: Colors.white,
      child: const Icon(
        Icons.checkroom,
        size: 80,
        color: Colors.grey,
      ),
    );
  }
}
