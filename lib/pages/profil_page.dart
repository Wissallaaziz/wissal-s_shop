import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../services/authentification_service.dart';
import 'connexion_page.dart';

class ProfilPage extends StatefulWidget {
  const ProfilPage({super.key});

  @override
  State<ProfilPage> createState() => _ProfilPageState();
}

class _ProfilPageState extends State<ProfilPage> {
  final _formKey = GlobalKey<FormState>();

  final _dateNaissanceController = TextEditingController();
  final _adresseController = TextEditingController();
  final _codePostalController = TextEditingController();
  final _villeController = TextEditingController();

  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _baseDeDonnees =
      FirebaseFirestore.instance;

  bool _chargement = true;
  bool _modeModification = false;
  bool _enregistrement = false;

  @override
  void initState() {
    super.initState();
    _chargerProfil();
  }

  Future<void> _chargerProfil() async {
    final utilisateur = _auth.currentUser;

    if (utilisateur == null) {
      if (mounted) {
        setState(() {
          _chargement = false;
        });
      }
      return;
    }

    try {
      final document = await _baseDeDonnees
          .collection('utilisateurs')
          .doc(utilisateur.uid)
          .get();

      if (document.exists) {
        final donnees = document.data()!;

        _dateNaissanceController.text =
            donnees['dateNaissance'] ?? '';
        _adresseController.text =
            donnees['adresse'] ?? '';
        _codePostalController.text =
            donnees['codePostal'] ?? '';
        _villeController.text =
            donnees['ville'] ?? '';
      }
    } catch (e) {
      _afficherMessage('Impossible de charger le profil.');
    }

    if (mounted) {
      setState(() {
        _chargement = false;
      });
    }
  }

  Future<void> _sauvegarderProfil() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final utilisateur = _auth.currentUser;

    if (utilisateur == null) {
      _afficherMessage('Aucun utilisateur connecté.');
      return;
    }

    setState(() {
      _enregistrement = true;
    });

    try {
      await _baseDeDonnees
          .collection('utilisateurs')
          .doc(utilisateur.uid)
          .update({
        'dateNaissance':
            _dateNaissanceController.text.trim(),
        'adresse': _adresseController.text.trim(),
        'codePostal':
            _codePostalController.text.trim(),
        'ville': _villeController.text.trim(),
      });

      if (!mounted) return;

      setState(() {
        _modeModification = false;
        _enregistrement = false;
      });

      _afficherMessage('Profil enregistré avec succès.');
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _enregistrement = false;
      });

      _afficherMessage(
        'Erreur lors de l’enregistrement.',
      );
    }
  }

  void _activerModification() {
    setState(() {
      _modeModification = true;
    });
  }

  void _annulerModification() {
    _chargerProfil();

    setState(() {
      _modeModification = false;
    });
  }

  Future<void> _seDeconnecter() async {
    try {
      await AuthentificationService().seDeconnecter();

      if (!mounted) return;

      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(
          builder: (context) => const ConnexionPage(),
        ),
        (route) => false,
      );
    } catch (e) {
      _afficherMessage(
        'Erreur lors de la déconnexion.',
      );
    }
  }

  void _afficherMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Widget _construireChamp({
    required String titre,
    required TextEditingController controller,
    required String messageErreur,
    TextInputType type = TextInputType.text,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: TextFormField(
        controller: controller,
        enabled: _modeModification,
        keyboardType: type,
        decoration: InputDecoration(
          labelText: titre,
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
        validator: (valeur) {
          if (valeur == null || valeur.trim().isEmpty) {
            return messageErreur;
          }

          if (titre == 'Code postal' &&
              !RegExp(r'^\d+$').hasMatch(valeur.trim())) {
            return 'Le code postal doit contenir uniquement des chiffres.';
          }

          return null;
        },
      ),
    );
  }

  @override
  void dispose() {
    _dateNaissanceController.dispose();
    _adresseController.dispose();
    _codePostalController.dispose();
    _villeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const couleurNoir = Color(0xFF22201E);

    final utilisateur = _auth.currentUser;

    if (_chargement) {
      return const Center(
        child: CircularProgressIndicator(
          color: couleurNoir,
        ),
      );
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Center(
              child: Icon(
                Icons.account_circle_outlined,
                size: 85,
                color: couleurNoir,
              ),
            ),

            const SizedBox(height: 25),

            const Text(
              'Informations personnelles',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: couleurNoir,
              ),
            ),

            const SizedBox(height: 20),

            TextFormField(
              initialValue: utilisateur?.email ?? '',
              readOnly: true,
              decoration: InputDecoration(
                labelText: 'Adresse e-mail',
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),

            const SizedBox(height: 18),

            TextFormField(
              initialValue: '••••••••',
              readOnly: true,
              obscureText: true,
              decoration: InputDecoration(
                labelText: 'Mot de passe',
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),

            const SizedBox(height: 18),

            _construireChamp(
              titre: 'Date de naissance',
              controller: _dateNaissanceController,
              messageErreur:
                  'Veuillez saisir votre date de naissance.',
            ),

            _construireChamp(
              titre: 'Adresse',
              controller: _adresseController,
              messageErreur:
                  'Veuillez saisir votre adresse.',
            ),

            _construireChamp(
              titre: 'Code postal',
              controller: _codePostalController,
              messageErreur:
                  'Veuillez saisir votre code postal.',
              type: TextInputType.number,
            ),

            _construireChamp(
              titre: 'Ville',
              controller: _villeController,
              messageErreur:
                  'Veuillez saisir votre ville.',
            ),

            const SizedBox(height: 10),

            if (!_modeModification)
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _activerModification,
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
                    'Modifier',
                    style: TextStyle(fontSize: 15),
                  ),
                ),
              ),

            if (_modeModification) ...[
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _enregistrement
                      ? null
                      : _sauvegarderProfil,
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
                  child: _enregistrement
                      ? const CircularProgressIndicator(
                          color: Colors.white,
                        )
                      : const Text(
                          'Enregistrer',
                          style: TextStyle(fontSize: 15),
                        ),
                ),
              ),

              const SizedBox(height: 10),

              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: _enregistrement
                      ? null
                      : _annulerModification,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: couleurNoir,
                    padding: const EdgeInsets.symmetric(
                      vertical: 16,
                    ),
                    side: const BorderSide(
                      color: couleurNoir,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: const Text('Annuler'),
                ),
              ),
            ],

            const SizedBox(height: 15),

            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: _seDeconnecter,
                icon: const Icon(Icons.logout),
                label: const Text('Se déconnecter'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: couleurNoir,
                  padding: const EdgeInsets.symmetric(
                    vertical: 16,
                  ),
                  side: const BorderSide(
                    color: couleurNoir,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
