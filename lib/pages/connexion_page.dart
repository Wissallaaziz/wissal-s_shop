import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';

import '../services/authentification_service.dart';
import 'accueil_page.dart';

class ConnexionPage extends StatefulWidget {
  const ConnexionPage({super.key});

  @override
  State<ConnexionPage> createState() => _ConnexionPageState();
}

class _ConnexionPageState extends State<ConnexionPage> {
  final _formulaireKey = GlobalKey<FormState>();

  final _emailController = TextEditingController();
  final _motDePasseController = TextEditingController();

  final _authentificationService = AuthentificationService();

  bool _motDePasseVisible = false;
  bool _chargement = false;

  static const Color _couleurFond = Color(0xFFF7F3ED);
  static const Color _couleurTexte = Color(0xFF22201E);
  static const Color _couleurBeige = Color(0xFFE5D8C8);

  @override
  void dispose() {
    _emailController.dispose();
    _motDePasseController.dispose();
    super.dispose();
  }

  Future<void> _seConnecter() async {
    if (!_formulaireKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _chargement = true;
    });

    try {
      // Connexion Firebase Authentication
      final utilisateur =
          await _authentificationService.seConnecter(
        email: _emailController.text.trim(),
        motDePasse: _motDePasseController.text,
      );

      if (utilisateur == null) {
        throw Exception('Identifiants incorrects.');
      }

      final firestore = FirebaseFirestore.instance;

      debugPrint('========== DIAGNOSTIC FIREBASE ==========');
      debugPrint(
        'Projet Firebase : ${Firebase.app().options.projectId}',
      );
      debugPrint(
        'Compte connecté : ${utilisateur.email}',
      );
      debugPrint(
        'UID Authentication : ${utilisateur.uid}',
      );

      // Lecture du profil de l'utilisateur connecté uniquement.
      final referenceDocument = firestore
          .collection('utilisateurs')
          .doc(utilisateur.uid);

      debugPrint(
        'Chemin Firestore : ${referenceDocument.path}',
      );

      DocumentSnapshot<Map<String, dynamic>> document;

      try {
        document = await referenceDocument.get(
          const GetOptions(source: Source.server),
        );

        debugPrint(
          'Lecture Firestore réussie : ${document.exists}',
        );
      } on FirebaseException catch (e) {
        debugPrint(
          'ERREUR FIRESTORE : ${e.code} - ${e.message}',
        );

        rethrow;
      }

      debugPrint('==========================================');

      if (!document.exists) {
        throw Exception(
          'Profil utilisateur introuvable dans Firestore. '
          'Vérifiez le document correspondant à votre UID.',
        );
      }

      // Récupération du rôle
      final donnees = document.data();

      final String role =
          donnees?['role'] as String? ?? '';

      debugPrint('Rôle récupéré : $role');

      if (role != 'admin' && role != 'user') {
        throw Exception(
          'Rôle utilisateur invalide dans Firestore.',
        );
      }

      if (!mounted) return;

      // Navigation vers la page d'accueil
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => AccueilPage(role: role),
        ),
      );
    } on FirebaseException catch (e) {
      debugPrint(
        'Erreur Firebase : ${e.code} - ${e.message}',
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Erreur Firebase : ${e.message ?? e.code}',
          ),
          backgroundColor: _couleurTexte,
          behavior: SnackBarBehavior.floating,
        ),
      );
    } catch (e) {
      debugPrint('Erreur de connexion : $e');

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            e.toString().replaceFirst('Exception: ', ''),
          ),
          backgroundColor: _couleurTexte,
          behavior: SnackBarBehavior.floating,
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

  InputDecoration _decorationChamp({
    required String label,
    required IconData icone,
    Widget? suffixIcon,
  }) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(
        icone,
        color: _couleurTexte,
      ),
      suffixIcon: suffixIcon,
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 18,
        vertical: 18,
      ),
      labelStyle: const TextStyle(
        color: Colors.black54,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(
          color: _couleurBeige,
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(
          color: _couleurTexte,
          width: 1.5,
        ),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(
          color: Colors.redAccent,
        ),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(
          color: Colors.redAccent,
          width: 1.5,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _couleurFond,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(
              horizontal: 28,
              vertical: 30,
            ),
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: 430,
              ),
              child: Form(
                key: _formulaireKey,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Identité visuelle de la boutique
                    Container(
                      width: 76,
                      height: 76,
                      decoration: BoxDecoration(
                        border: Border.all(
                          color: _couleurTexte,
                          width: 1.2,
                        ),
                        shape: BoxShape.circle,
                      ),
                      child: const Center(
                        child: Text(
                          'W',
                          style: TextStyle(
                            fontSize: 42,
                            fontFamily: 'serif',
                            color: _couleurTexte,
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 18),

                    const Text(
                      'WISSAL’S SHOP',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 25,
                        letterSpacing: 3,
                        fontWeight: FontWeight.w500,
                        color: _couleurTexte,
                      ),
                    ),

                    const SizedBox(height: 8),

                    const Text(
                      'LA MODE, EN TOUTE ÉLÉGANCE',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 10,
                        letterSpacing: 2,
                        color: Colors.black54,
                      ),
                    ),

                    const SizedBox(height: 48),

                    const Text(
                      'Bienvenue',
                      style: TextStyle(
                        fontSize: 32,
                        fontFamily: 'serif',
                        color: _couleurTexte,
                      ),
                    ),

                    const SizedBox(height: 10),

                    const Text(
                      'Connectez-vous à votre compte',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.black54,
                      ),
                    ),

                    const SizedBox(height: 35),

                    // Adresse e-mail
                    TextFormField(
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.next,
                      decoration: _decorationChamp(
                        label: 'Adresse e-mail',
                        icone: Icons.email_outlined,
                      ),
                      validator: (value) {
                        if (value == null ||
                            value.trim().isEmpty) {
                          return 'Veuillez saisir votre e-mail.';
                        }

                        if (!value.contains('@') ||
                            !value.contains('.')) {
                          return 'Adresse e-mail invalide.';
                        }

                        return null;
                      },
                    ),

                    const SizedBox(height: 18),

                    // Mot de passe
                    TextFormField(
                      controller: _motDePasseController,
                      obscureText: !_motDePasseVisible,
                      textInputAction: TextInputAction.done,
                      onFieldSubmitted: (_) {
                        if (!_chargement) {
                          _seConnecter();
                        }
                      },
                      decoration: _decorationChamp(
                        label: 'Mot de passe',
                        icone: Icons.lock_outline,
                        suffixIcon: IconButton(
                          onPressed: () {
                            setState(() {
                              _motDePasseVisible =
                                  !_motDePasseVisible;
                            });
                          },
                          icon: Icon(
                            _motDePasseVisible
                                ? Icons.visibility_off_outlined
                                : Icons.visibility_outlined,
                            color: _couleurTexte,
                          ),
                        ),
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Veuillez saisir votre mot de passe.';
                        }

                        return null;
                      },
                    ),

                    const SizedBox(height: 28),

                    // Bouton de connexion
                    SizedBox(
                      width: double.infinity,
                      height: 56,
                      child: ElevatedButton(
                        onPressed:
                            _chargement ? null : _seConnecter,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: _couleurTexte,
                          foregroundColor: Colors.white,
                          disabledBackgroundColor:
                              Colors.black54,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        child: _chargement
                            ? const SizedBox(
                                width: 24,
                                height: 24,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : const Text(
                                'SE CONNECTER',
                                style: TextStyle(
                                  fontSize: 13,
                                  letterSpacing: 2,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                      ),
                    ),

                    const SizedBox(height: 35),

                    const Text(
                      'UNE TOUCHE D’ÉLÉGANCE AU QUOTIDIEN',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 9,
                        letterSpacing: 1.5,
                        color: Colors.black54,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
