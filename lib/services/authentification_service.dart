import 'package:firebase_auth/firebase_auth.dart';

class AuthentificationService {
  final FirebaseAuth _authentification = FirebaseAuth.instance;

  Future<User?> seConnecter({
    required String email,
    required String motDePasse,
  }) async {
    try {
      final resultat =
          await _authentification.signInWithEmailAndPassword(
        email: email.trim(),
        password: motDePasse,
      );

      return resultat.user;
    } on FirebaseAuthException catch (e) {
      throw Exception(
        'Erreur d’authentification : ${e.message}',
      );
    }
  }

  Future<void> seDeconnecter() async {
    await _authentification.signOut();
  }
}
