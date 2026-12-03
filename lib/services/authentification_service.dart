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
        email: email,
        password: motDePasse,
      );

      return resultat.user;
   } on FirebaseAuthException {
  return null;
   }
  }

  Future<void> seDeconnecter() async {
    await _authentification.signOut();
  }
}
