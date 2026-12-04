import 'dart:async';
import 'package:flutter/material.dart';
import '../models/vetement.dart';
import '../services/vetement_service.dart';
import '../services/detection_categorie_service.dart';

class AjouterVetementPage extends StatefulWidget {
  const AjouterVetementPage({super.key});

  @override
  State<AjouterVetementPage> createState() =>
      _AjouterVetementPageState();
}

class _AjouterVetementPageState
    extends State<AjouterVetementPage> {
  final _formKey = GlobalKey<FormState>();

  final _titreController = TextEditingController();
  final _imageUrlController = TextEditingController();
  final _tailleController = TextEditingController();
  final _marqueController = TextEditingController();
  final _prixController = TextEditingController();
  final _categorieController = TextEditingController();

  final DetectionCategorieService _serviceIA =
      DetectionCategorieService();

  String? _categorieDetectee;
  String? _erreurDetection;

  bool _chargement = false;
  bool _predictionEnCours = false;

  Timer? _timerPrediction;
  int _numeroPrediction = 0;

  @override
  void initState() {
    super.initState();
    _initialiserModeleIA();
  }

  Future<void> _initialiserModeleIA() async {
    try {
      await _serviceIA.initialiser();
    } catch (erreur) {
      debugPrint('Erreur de chargement du modèle IA : $erreur');

      if (!mounted) return;

      setState(() {
        _erreurDetection =
            'Le modèle IA n’a pas pu être chargé.';
      });
    }
  }

  bool _estUneUrlValide(String valeur) {
    final uri = Uri.tryParse(valeur.trim());

    return uri != null &&
        (uri.scheme == 'http' || uri.scheme == 'https') &&
        uri.host.isNotEmpty;
  }

  void _programmerPrediction(String valeur) {
    _timerPrediction?.cancel();

    _numeroPrediction++;

    setState(() {
      _categorieDetectee = null;
      _categorieController.clear();
      _erreurDetection = null;
      _predictionEnCours = false;
    });

    if (!_estUneUrlValide(valeur.trim())) {
      return;
    }

    _timerPrediction = Timer(
      const Duration(milliseconds: 800),
      _predireCategorie,
    );
  }

  Future<void> _predireCategorie() async {
    final url = _imageUrlController.text.trim();

    if (!_estUneUrlValide(url)) {
      return;
    }

    if (!_serviceIA.estPret) {
      if (!mounted) return;

      setState(() {
        _erreurDetection =
            'Le modèle IA n’est pas encore prêt.';
      });

      return;
    }

    final numero = ++_numeroPrediction;

    setState(() {
      _predictionEnCours = true;
      _erreurDetection = null;
    });

    try {
      final categorie =
          await _serviceIA.predireCategorieDepuisUrl(url);

      if (!mounted || numero != _numeroPrediction) {
        return;
      }

      setState(() {
        _categorieDetectee = categorie;
        _categorieController.text = categorie;
        _predictionEnCours = false;
      });
    } catch (erreur) {
      debugPrint('Erreur de détection : $erreur');

      if (!mounted || numero != _numeroPrediction) {
        return;
      }

      setState(() {
        _predictionEnCours = false;
        _categorieDetectee = null;
        _categorieController.clear();
        _erreurDetection =
            'La détection a échoué. Vérifie le lien de l’image.';
      });
    }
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

    if (_categorieDetectee == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'La catégorie doit être détectée avant l’enregistrement.',
          ),
        ),
      );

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
        categorie: _categorieDetectee!,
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
          content: Text(
            'Erreur lors de l’enregistrement : $erreur',
          ),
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
    _timerPrediction?.cancel();
    _serviceIA.fermer();

    _titreController.dispose();
    _imageUrlController.dispose();
    _tailleController.dispose();
    _marqueController.dispose();
    _prixController.dispose();
    _categorieController.dispose();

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
                onChanged: _programmerPrediction,
              ),
              if (_predictionEnCours)
                const Padding(
                  padding: EdgeInsets.only(bottom: 18),
                  child: Row(
                    children: [
                      SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                        ),
                      ),
                      SizedBox(width: 12),
                      Text('Analyse de l’image en cours...'),
                    ],
                  ),
                ),
              if (_erreurDetection != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 18),
                  child: Text(
                    _erreurDetection!,
                    style: const TextStyle(
                      color: Colors.red,
                    ),
                  ),
                ),
              _construireChamp(
                titre: 'Nom du vêtement',
                controller: _titreController,
                messageErreur: 'Veuillez saisir le nom du vêtement.',
              ),
              TextFormField(
                controller: _categorieController,
                readOnly: true,
                decoration: InputDecoration(
                  labelText: 'Catégorie détectée par l’IA',
                  hintText: 'Ajoute une image pour détecter',
                  filled: true,
                  fillColor: Colors.white,
                  suffixIcon: const Icon(Icons.auto_awesome),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                validator: (valeur) {
                  if (_categorieDetectee == null ||
                      valeur == null ||
                      valeur.trim().isEmpty) {
                    return 'La catégorie sera détectée par l’IA.';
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
                  onPressed: _chargement
                      ? null
                      : _enregistrerVetement,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: couleurNoir,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      vertical: 16,
                    ),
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
