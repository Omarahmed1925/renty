import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class ActivityScreen extends StatelessWidget {
  const ActivityScreen({super.key});

  static const _brand = Color(0xFF5B5CE2);
  static const _accentYellow = Color(0xFFF2DA77);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Activity')),
      body: const Center(
        child: Text('Your bookings & recent activity will appear here.'),
      ),
      bottomNavigationBar: const _BottomNav(currentIndex: 1),
    );
  }
}

class _BottomNav extends StatelessWidget {
  final int currentIndex; // 0=home, 1=activity, 2=profile
  const _BottomNav({required this.currentIndex});

  @override
  Widget build(BuildContext context) {
    return NavigationBar(
      selectedIndex: currentIndex,
      onDestinationSelected: (i) {
        if (i == 0) context.go('/cars');
        if (i == 1) context.go('/activity');
        if (i == 2) context.go('/profile');
      },
      indicatorColor: ActivityScreen._accentYellow.withOpacity(.35),
      destinations: const [
        NavigationDestination(icon: Icon(Icons.home_rounded), label: 'Home'),
        NavigationDestination(icon: Icon(Icons.local_activity_rounded), label: 'Activity'),
        NavigationDestination(icon: Icon(Icons.person_rounded), label: 'Profile'),
      ],
    );
  }
}
