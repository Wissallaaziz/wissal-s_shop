import 'package:flutter/material.dart';
import 'profil_page.dart';
import 'acheter_page.dart';
import 'panier_page.dart';
import 'ajouter_vetement_page.dart';

class AccueilPage extends StatefulWidget {
  final String role;

  const AccueilPage({
    super.key,
    required this.role,
  });

  @override
  State<AccueilPage> createState() => _AccueilPageState();
}

class _AccueilPageState extends State<AccueilPage> {
  int _indexSelectionne = 0;

  List<String> get _titres => [
        'Acheter',
        'Mon panier',
        'Mon profil',
      ];

  List<Widget> get _pages => [
        AcheterPage(role: widget.role),
        const PanierPage(),
        const ProfilPage(),
      ];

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
        title: Text(
          _titres[_indexSelectionne],
          style: const TextStyle(
            color: couleurNoir,
            fontSize: 22,
            fontFamily: 'serif',
            fontWeight: FontWeight.w400,
          ),
        ),
      ),
      body: _pages[_indexSelectionne],
      floatingActionButton: FloatingActionButton(
        backgroundColor: couleurNoir,
        foregroundColor: Colors.white,
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const AjouterVetementPage(),
            ),
          );
        },
        child: const Icon(Icons.add),
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _indexSelectionne,
        onTap: (index) {
          setState(() {
            _indexSelectionne = index;
          });
        },
        backgroundColor: Colors.white,
        selectedItemColor: couleurNoir,
        unselectedItemColor: Colors.black45,
        selectedLabelStyle: const TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
        ),
        unselectedLabelStyle: const TextStyle(
          fontSize: 11,
        ),
        type: BottomNavigationBarType.fixed,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.shopping_bag_outlined),
            label: 'Acheter',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.shopping_cart_outlined),
            label: 'Panier',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            label: 'Profil',
          ),
        ],
      ),
    );
  }
}
