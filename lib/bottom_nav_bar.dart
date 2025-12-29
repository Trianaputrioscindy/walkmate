import 'package:flutter/material.dart';
import 'package:myapp/beranda.dart';
import 'package:myapp/profil.dart';
import 'package:myapp/pengaturan.dart';
import 'package:myapp/navigation_provider.dart';
import 'package:provider/provider.dart';

class BottomNavBar extends StatelessWidget {
  const BottomNavBar({super.key});

  static const List<Widget> _widgetOptions = <Widget>[
    ProfilPage(),
    BerandaPage(),
    PengaturanPage(),
  ];

  @override
  Widget build(BuildContext context) {
    final navigationProvider = Provider.of<NavigationProvider>(context);

    return Scaffold(
      body: IndexedStack(
        index: navigationProvider.selectedIndex,
        children: _widgetOptions,
      ),
      bottomNavigationBar: BottomNavigationBar(
        backgroundColor: Colors.white,
        selectedItemColor: const Color(0xFF0096E1), // Changed to blue
        unselectedItemColor: Colors.grey[400],
        currentIndex: navigationProvider.selectedIndex,
        onTap: (index) => navigationProvider.setIndex(index),
        elevation: 10,
        type: BottomNavigationBarType.fixed,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            activeIcon: Icon(Icons.person),
            label: 'Profil',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.directions_walk_outlined),
            activeIcon: Icon(Icons.directions_walk),
            label: 'Beranda',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.settings_outlined),
            activeIcon: Icon(Icons.settings),
            label: 'Pengaturan',
          ),
        ],
      ),
    );
  }
}
