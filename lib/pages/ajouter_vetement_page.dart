import 'package:flutter/material.dart';
import '../models/vetement.dart';
import '../services/vetement_service.dart';

class AjouterVetementPage extends StatefulWidget {
  const AjouterVetementPage({super.key});

  @override
  State<AjouterVetementPage> createState() =>
      _AjouterVetementPageState();
}

class _AjouterVetementPageState extends State<AjouterVetementPage> {
  final _formKey = GlobalKey<FormState>();

  final _titreController = TextEditingController();
  final _imageUrlController = TextEditingController();
  final _tailleController = TextEditingController();
  final _marqueController = TextEditingController();
  final _prixController = TextEditingController();

  String? _categorieSelectionnee;
  bool _chargement = false;

  final List<String> _categories = [
    'Haut',
    'Pantalon',
    'Short',
    'Robe',
    'Jupe',
    'Veste',
    'Autre',
  ];

  bool _estUneUrlValide(String valeur) {
    final uri = Uri.tryParse(valeur.trim());

    return uri != null &&
        (uri.scheme == 'http' || uri.scheme == 'https') &&
        uri.host.isNotEmpty;
  }

  Widget _construireChamp({
    required String titre,
    required TextEditingController controller,
    required String messageErreur,
    TextInputType type = TextInputType.text,
    String? Function(String?)? validation,
    void Function(String)? onChanged,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: TextFormField(
        controller: controller,
        keyboardType: type,
        onChanged: onChanged,
        decoration: InputDecoration(
          labelText: titre,
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
        validator: validation ??
            (valeur) {
              if (valeur == null || valeur.trim().isEmpty) {
                return messageErreur;
              }
              return null;
            },
      ),
    );
  }

  Future<void> _enregistrerVetement() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final prix = double.tryParse(
      _prixController.text.trim().replaceAll(',', '.'),
    );

    if (prix == null || prix <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Veuillez saisir un prix valide.'),
        ),
      );
      return;
    }

    setState(() {
      _chargement = true;
    });

    try {
      final vetement = Vetement(
        id: '',
        titre: _titreController.text.trim(),
        categorie: _categorieSelectionnee!,
        taille: _tailleController.text.trim(),
        marque: _marqueController.text.trim(),
        prix: prix,
        imageUrl: _imageUrlController.text.trim(),
      );

      await VetementService().ajouterVetement(vetement);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Vêtement ajouté avec succès.'),
        ),
      );

      Navigator.pop(context);
    } catch (erreur) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Erreur lors de l’enregistrement : $erreur'),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _chargement = false;
        });
      }
    }
  }

  @override
  void dispose() {
    _titreController.dispose();
    _imageUrlController.dispose();
    _tailleController.dispose();
    _marqueController.dispose();
    _prixController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const couleurFond = Color(0xFFF7F3ED);
    const couleurNoir = Color(0xFF22201E);

    return Scaffold(
      backgroundColor: couleurFond,
      appBar: AppBar(
        title: const Text('Ajouter un vêtement'),
        backgroundColor: couleurFond,
        foregroundColor: couleurNoir,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: double.infinity,
                height: 190,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.black12),
                ),
                child: _imageUrlController.text.trim().isEmpty
                    ? const Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.image_outlined,
                            size: 45,
                            color: couleurNoir,
                          ),
                          SizedBox(height: 10),
                          Text('Aperçu de l’image'),
                        ],
                      )
                    : ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.network(
                          _imageUrlController.text.trim(),
                          fit: BoxFit.contain,
                          errorBuilder: (context, erreur, trace) {
                            return const Center(
                              child: Text(
                                'Impossible de charger cette image.',
                              ),
                            );
                          },
                        ),
                      ),
              ),
              const SizedBox(height: 20),
              _construireChamp(
                titre: 'Lien de l’image',
                controller: _imageUrlController,
                messageErreur: 'Veuillez saisir un lien d’image.',
                type: TextInputType.url,
                validation: (valeur) {
                  if (valeur == null || valeur.trim().isEmpty) {
                    return 'Veuillez saisir un lien d’image.';
                  }

                  if (!_estUneUrlValide(valeur)) {
                    return 'Veuillez saisir une URL valide.';
                  }

                  return null;
                },
                onChanged: (valeur) {
                  setState(() {});
                },
              ),
              _construireChamp(
                titre: 'Nom du vêtement',
                controller: _titreController,
                messageErreur: 'Veuillez saisir le nom du vêtement.',
              ),
              DropdownButtonFormField<String>(
                decoration: InputDecoration(
                  labelText: 'Catégorie',
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                initialValue: _categorieSelectionnee,
                items: _categories.map((categorie) {
                  return DropdownMenuItem(
                    value: categorie,
                    child: Text(categorie),
                  );
                }).toList(),
                onChanged: (valeur) {
                  setState(() {
                    _categorieSelectionnee = valeur;
                  });
                },
                validator: (valeur) {
                  if (valeur == null) {
                    return 'Veuillez choisir une catégorie.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 18),
              _construireChamp(
                titre: 'Taille',
                controller: _tailleController,
                messageErreur: 'Veuillez saisir la taille.',
              ),
              _construireChamp(
                titre: 'Marque',
                controller: _marqueController,
                messageErreur: 'Veuillez saisir la marque.',
              ),
              _construireChamp(
                titre: 'Prix (DH)',
                controller: _prixController,
                messageErreur: 'Veuillez saisir le prix.',
                type: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                validation: (valeur) {
                  if (valeur == null || valeur.trim().isEmpty) {
                    return 'Veuillez saisir le prix.';
                  }

                  final prix = double.tryParse(
                    valeur.trim().replaceAll(',', '.'),
                  );

                  if (prix == null || prix <= 0) {
                    return 'Veuillez saisir un prix valide.';
                  }

                  return null;
                },
              ),
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _chargement ? null : _enregistrerVetement,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: couleurNoir,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  child: _chargement
                      ? const CircularProgressIndicator(
                          color: Colors.white,
                        )
                      : const Text('Enregistrer le vêtement'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
