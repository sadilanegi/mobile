import 'package:flutter/material.dart';
import 'package:tomoboshi/features/adventures/presentation/screens/adventures_screen.dart';
import 'package:tomoboshi/features/maps/presentation/screens/maps_screen.dart';
import 'package:tomoboshi/features/profile/presentation/screens/profile_screen.dart';

class MainTabScreen extends StatefulWidget {
  const MainTabScreen({super.key});

  @override
  State<MainTabScreen> createState() => _MainTabScreenState();
}

class _MainTabScreenState extends State<MainTabScreen> {
  int _selectedIndex = 0; // Default to Adventures

  // static const List<String> _titles = ['Adventures', 'Maps', 'Profile'];

  // List of screens for each tab
  static const List<Widget> _screens = [
    AdventuresScreen(),
    MapsScreen(),
    ProfileScreen(),
  ];

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // appBar: AppBar(
      //   title: Text(_titles[_selectedIndex]),
      //   backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      // ),
      body: IndexedStack(index: _selectedIndex, children: _screens),
      bottomNavigationBar: BottomNavigationBar(
        items: const <BottomNavigationBarItem>[
          BottomNavigationBarItem(
            icon: Icon(Icons.explore),
            label: 'Adventures',
          ),
          BottomNavigationBarItem(icon: Icon(Icons.map), label: 'Maps'),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profile'),
        ],
        currentIndex: _selectedIndex,
        selectedItemColor: Colors.deepPurple,
        onTap: _onItemTapped,
      ),
    );
  }
}
