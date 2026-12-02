import 'package:flutter/material.dart';
import 'acheter_page.dart';
class AccueilPage extends StatefulWidget {
  const AccueilPage({super.key});

  @override
  State<AccueilPage> createState() => _AccueilPageState();
}

class _AccueilPageState extends State<AccueilPage> {
  int _indexSelectionne = 0;

  final List<String> _titres = [
    'Acheter',
    'Mon panier',
    'Mon profil',
  ];

  @override
  Widget build(BuildContext context) {
    const couleurFond = Color(0xFFF7F3ED);
    const couleurNoir = Color(0xFF22201E);

    final List<Widget> pages = [
      _construirePageAcheter(),
      _construirePagePanier(),
      _construirePageProfil(),
    ];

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

      body: pages[_indexSelectionne],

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

  Widget _construirePageAcheter() {
  return const AcheterPage();
}

  Widget _construirePagePanier() {
    return const Center(
      child: Text(
        'Votre panier est vide',
        style: TextStyle(
          fontSize: 16,
          color: Color(0xFF22201E),
        ),
      ),
    );
  }

  Widget _construirePageProfil() {
    return const Center(
      child: Text(
        'Mon profil',
        style: TextStyle(
          fontSize: 18,
          fontFamily: 'serif',
          color: Color(0xFF22201E),
        ),
      ),
    );
  }
}
