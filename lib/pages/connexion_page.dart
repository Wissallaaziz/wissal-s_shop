import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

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
      // Connexion avec Firebase Authentication
      final utilisateur =
          await _authentificationService.seConnecter(
        email: _emailController.text.trim(),
        motDePasse: _motDePasseController.text,
      );

      if (utilisateur == null) {
        throw Exception('Identifiants incorrects.');
      }

      // Récupération du profil dans Firestore
      final document = await FirebaseFirestore.instance
          .collection('utilisateurs')
          .doc(utilisateur.uid)
          .get();

      if (!document.exists) {
        throw Exception('Profil utilisateur introuvable.');
      }

      // Récupération du rôle
      final String role =
          document.data()?['role'] as String? ?? '';

      if (role != 'admin' && role != 'user') {
        throw Exception('Rôle utilisateur invalide.');
      }

      if (!mounted) return;

      // Redirection vers l'accueil
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => AccueilPage(role: role),
        ),
      );
    } catch (erreur) {
      try {
        await _authentificationService.seDeconnecter();
      } catch (_) {
        // La déconnexion ne doit pas bloquer l'affichage de l'erreur.
      }

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            erreur.toString().replaceFirst('Exception: ', ''),
          ),
          backgroundColor: Colors.red,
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
  Widget build(BuildContext context) {
    const couleurFond = Color(0xFFF7F3ED);
    const couleurNoir = Color(0xFF22201E);

    return Scaffold(
      backgroundColor: couleurFond,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(
              horizontal: 28,
              vertical: 24,
            ),
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: 430,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: couleurNoir,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: const Center(
                          child: Text(
                            'W',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 27,
                              fontWeight: FontWeight.w300,
                              fontFamily: 'serif',
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      const Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'WISSAL’S SHOP',
                            style: TextStyle(
                              color: couleurNoir,
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 2,
                            ),
                          ),
                          SizedBox(height: 4),
                          Text(
                            'LA MODE, EN TOUTE ÉLÉGANCE',
                            style: TextStyle(
                              color: Colors.black54,
                              fontSize: 9,
                              letterSpacing: 1.3,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),

                  const SizedBox(height: 65),

                  const Text(
                    'Bienvenue',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: couleurNoir,
                      fontSize: 34,
                      fontWeight: FontWeight.w400,
                      fontFamily: 'serif',
                    ),
                  ),

                  const SizedBox(height: 12),

                  const Text(
                    'Connectez-vous pour découvrir votre boutique.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.black54,
                      fontSize: 14,
                    ),
                  ),

                  const SizedBox(height: 40),

                  Form(
                    key: _formulaireKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'ADRESSE E-MAIL',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 1.2,
                            color: couleurNoir,
                          ),
                        ),

                        const SizedBox(height: 10),

                        TextFormField(
                          controller: _emailController,
                          keyboardType: TextInputType.emailAddress,
                          decoration: _decorationChamp(
                            'Votre adresse e-mail',
                          ),
                          validator: (valeur) {
                            if (valeur == null ||
                                valeur.trim().isEmpty) {
                              return 'Veuillez saisir votre e-mail';
                            }
                            return null;
                          },
                        ),

                        const SizedBox(height: 24),

                        const Text(
                          'MOT DE PASSE',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 1.2,
                            color: couleurNoir,
                          ),
                        ),

                        const SizedBox(height: 10),

                        TextFormField(
                          controller: _motDePasseController,
                          obscureText: !_motDePasseVisible,
                          decoration: _decorationChamp(
                            'Votre mot de passe',
                          ).copyWith(
                            suffixIcon: IconButton(
                              onPressed: () {
                                setState(() {
                                  _motDePasseVisible =
                                      !_motDePasseVisible;
                                });
                              },
                              icon: Icon(
                                _motDePasseVisible
                                    ? Icons.visibility_outlined
                                    : Icons.visibility_off_outlined,
                                color: Colors.black54,
                                size: 20,
                              ),
                            ),
                          ),
                          validator: (valeur) {
                            if (valeur == null || valeur.isEmpty) {
                              return 'Veuillez saisir votre mot de passe';
                            }
                            return null;
                          },
                        ),

                        const SizedBox(height: 32),

                        SizedBox(
                          width: double.infinity,
                          height: 56,
                          child: ElevatedButton(
                            onPressed:
                                _chargement ? null : _seConnecter,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: couleurNoir,
                              foregroundColor: Colors.white,
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius:
                                    BorderRadius.circular(14),
                              ),
                            ),
                            child: _chargement
                                ? const SizedBox(
                                    width: 23,
                                    height: 23,
                                    child: CircularProgressIndicator(
                                      color: Colors.white,
                                      strokeWidth: 2,
                                    ),
                                  )
                                : const Text(
                                    'SE CONNECTER',
                                    style: TextStyle(
                                      fontSize: 12,
                                      letterSpacing: 2,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 55),

                  const Text(
                    'UNE TOUCHE D’ÉLÉGANCE AU QUOTIDIEN',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.black45,
                      fontSize: 9,
                      letterSpacing: 1.4,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  InputDecoration _decorationChamp(String indication) {
    return InputDecoration(
      hintText: indication,
      hintStyle: const TextStyle(
        color: Colors.black38,
        fontSize: 13,
      ),
      filled: true,
      fillColor: Colors.white.withValues(alpha: 0.75),
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 18,
        vertical: 18,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(
          color: Color(0xFFE5DED5),
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(
          color: Color(0xFF22201E),
          width: 1.2,
        ),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(
          color: Colors.red,
        ),
      ),
    );
  }
}
