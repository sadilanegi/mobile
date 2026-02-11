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
      bottomNavigationBar: Theme(
        data: Theme.of(context).copyWith(
          splashColor: Colors.transparent,
          highlightColor: Colors.transparent,
        ),
        child: BottomNavigationBar(
          items: <BottomNavigationBarItem>[
            BottomNavigationBarItem(
              icon: Image.asset(
                'assets/Adventures Inactive.png',
                width: 28,
                height: 28,
              ),
              activeIcon: Image.asset(
                'assets/Adventures Active.png',
                width: 28,
                height: 28,
              ),
              label: 'Adventures',
            ),
            BottomNavigationBarItem(
              icon: Image.asset(
                'assets/Map Inactive.png',
                width: 28,
                height: 28,
              ),
              activeIcon: Image.asset(
                'assets/Map Active.png',
                width: 28,
                height: 28,
              ),
              label: 'Maps',
            ),
            BottomNavigationBarItem(
              icon: Image.asset(
                'assets/Profile Inactive.png',
                width: 28,
                height: 28,
              ),
              activeIcon: Image.asset(
                'assets/Profile Active.png',
                width: 28,
                height: 28,
              ),
              label: 'Profile',
            ),
          ],
          currentIndex: _selectedIndex,
          type: BottomNavigationBarType.fixed,
          backgroundColor: const Color(0xFFF5C542),
          selectedItemColor: const Color(0xFF000000),
          unselectedItemColor: const Color(0xFF000000),
          selectedLabelStyle: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w900,
          ),
          unselectedLabelStyle: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w500,
          ),
          enableFeedback: true,
          onTap: _onItemTapped,
        ),
      ),
    );
  }
}
