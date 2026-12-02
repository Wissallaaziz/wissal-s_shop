import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/vetement.dart';

class VetementService {
  final FirebaseFirestore _baseDeDonnees =
      FirebaseFirestore.instance;


  Stream<List<Vetement>> obtenirVetements() {
    return _baseDeDonnees
        .collection('vetements')
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((document) {
        return Vetement.fromFirestore(
          document.id,
          document.data(),
        );
      }).toList();
    });
  }


  Future<void> ajouterVetement(Vetement vetement) async {
    await _baseDeDonnees
        .collection('vetements')
        .add(vetement.toFirestore());
  }

 
  Future<void> supprimerVetement(String id) async {
    await _baseDeDonnees
        .collection('vetements')
        .doc(id)
        .delete();
  }
}
