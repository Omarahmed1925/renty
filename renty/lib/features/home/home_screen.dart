import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  static const _brand = Color(0xFF5B5CE2);
  static const _accentYellow = Color(0xFFF2DA77);
  static const _bg = Color(0xFFF6F7FB);

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    final name = (user?.displayName?.trim().isNotEmpty ?? false)
        ? user!.displayName!.trim().split(' ').first
        : 'there';

    return Scaffold(
      backgroundColor: _bg,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          children: [
            // Brand row
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                RichText(
                  text: const TextSpan(
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w900,
                      color: Colors.black,
                    ),
                    children: [
                      TextSpan(text: 'Car'),
                      TextSpan(
                        text: 'Rent',
                        style: TextStyle(color: _brand),
                      ),
                    ],
                  ),
                ),
                // keep just a bell if you like (you can remove it too)
                IconButton(
                  tooltip: 'Notifications',
                  onPressed: () => context.go('/activity'),
                  icon: const Icon(Icons.notifications_none_rounded),
                ),
              ],
            ),

            const SizedBox(height: 16),

            // Greeting (no "good morning")
            Text(
              'Hi, $name',
              style: const TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.w800,
              ),
            ),

            const SizedBox(height: 16),

            // Search (NO filter icon)
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: const [
                  BoxShadow(
                    color: Colors.black12,
                    blurRadius: 8,
                    offset: Offset(0, 2),
                  )
                ],
              ),
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: const TextField(
                decoration: InputDecoration(
                  icon: Icon(Icons.search_rounded),
                  hintText: 'Search for cars, locations...',
                  border: InputBorder.none,
                ),
              ),
            ),

            const SizedBox(height: 18),

            // Offer card
            _OfferCard(onBookNow: () => context.go('/cars')),

            const SizedBox(height: 22),

            // Categories header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Categories',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
                ),
                TextButton(
                  onPressed: () => context.go('/cars'),
                  child: const Text('See all'),
                ),
              ],
            ),

            const SizedBox(height: 8),
            _CategoriesRow(onTapCategory: () => context.go('/cars')),

            const SizedBox(height: 22),

            // Popular cars header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Popular Cars',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
                ),
                TextButton(
                  onPressed: () => context.go('/cars'),
                  child: const Text('View all'),
                ),
              ],
            ),

            const SizedBox(height: 12),

            // Popular cars (with images)
            _PopularGrid(onTapCar: () => context.go('/cars')),
          ],
        ),
      ),

      // bottom nav (home/activity/profile)
      bottomNavigationBar: const _BottomNav(currentIndex: 0),
    );
  }
}

class _OfferCard extends StatelessWidget {
  const _OfferCard({required this.onBookNow});
  final VoidCallback onBookNow;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 170,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        gradient: const LinearGradient(
          colors: [Color(0xFF6C63FF), Color(0xFF4A42D4)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: const [
          BoxShadow(color: Colors.black12, blurRadius: 10, offset: Offset(0, 4))
        ],
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Special Offer',
            style: TextStyle(
              color: Colors.white,
              fontSize: 24,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Get 25% off on your first rental',
            style: TextStyle(color: Colors.white70, fontSize: 16),
          ),
          const Spacer(),
          ElevatedButton(
            onPressed: onBookNow,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: const Color(0xFF4A42D4),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: const Text('Book Now'),
          ),
        ],
      ),
    );
  }
}

class _CategoriesRow extends StatelessWidget {
  const _CategoriesRow({required this.onTapCategory});
  final VoidCallback onTapCategory;

  @override
  Widget build(BuildContext context) {
    Widget pill(IconData icon, String label, Color bg, VoidCallback onTap) => InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: onTap,
          child: Column(
            children: [
              Container(
                width: 84,
                height: 84,
                decoration: BoxDecoration(
                  color: bg,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Icon(icon, color: const Color(0xFF5B5CE2), size: 34),
              ),
              const SizedBox(height: 8),
              Text(label, style: const TextStyle(fontSize: 14)),
            ],
          ),
        );

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        pill(Icons.directions_car_filled_rounded, 'Economy', const Color(0xFFE2DEFF), 
            () => _navigateToCategory(context, 'Economy Cars', 'economy')),
        pill(Icons.local_taxi_rounded, 'Luxury', const Color(0xFFDFF5EF), 
            () => _navigateToCategory(context, 'Luxury Cars', 'luxury')),
        pill(Icons.directions_bus_filled_rounded, 'SUV', const Color(0xFFF3E3DB), 
            () => _navigateToCategory(context, 'SUV Cars', 'suv')),
        pill(Icons.electric_car_rounded, 'Electric', const Color(0xFFE7ECFF), 
            () => _navigateToCategory(context, 'Electric Cars', 'electric')),
      ],
    );
  }

  void _navigateToCategory(BuildContext context, String title, String category) {
    // Navigate to cars screen first, then to specific category
    context.go('/cars');
    // We'll handle the category navigation in the cars screen
  }
}

class _PopularGrid extends StatelessWidget {
  const _PopularGrid({required this.onTapCar});
  final VoidCallback onTapCar;

  @override
  Widget build(BuildContext context) {
    final items = [
      _CarCardData(
        title: 'Tesla Model 3',
        rating: 4.8,
        tag: 'Electric',
        asset: 'assets/images/cars/tesla_model_3.jpg',
      ),
      _CarCardData(
        title: 'BMW X5',
        rating: 4.7,
        tag: 'SUV',
        asset: 'assets/images/cars/bmw_x5.jpg',
      ),
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: items.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 14,
        crossAxisSpacing: 14,
        childAspectRatio: .74,
      ),
      itemBuilder: (_, i) => _CarCard(data: items[i], onTap: onTapCar),
    );
  }
}

class _CarCardData {
  final String title;
  final double rating;
  final String tag;
  final String asset;
  _CarCardData({required this.title, required this.rating, required this.tag, required this.asset});
}

class _CarCard extends StatelessWidget {
  const _CarCard({required this.data, required this.onTap});
  final _CarCardData data;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 8, offset: Offset(0, 3))],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // image
            ClipRRect(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
              child: AspectRatio(
                aspectRatio: 16 / 10,
                child: Image.asset(
                  data.asset,
                  fit: BoxFit.cover,
                ),
              ),
            ),
            const SizedBox(height: 10),
            // title
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Text(
                data.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
              ),
            ),
            const SizedBox(height: 6),
            // rating + tag
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Row(
                children: [
                  const Icon(Icons.star_rounded, size: 18, color: Color(0xFFFFB703)),
                  const SizedBox(width: 4),
                  Text('${data.rating}', style: const TextStyle(fontWeight: FontWeight.w600)),
                  const SizedBox(width: 8),
                  Text('• ${data.tag}', style: const TextStyle(color: Colors.black54)),
                ],
              ),
            ),
          ],
        ),
      ),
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
        if (i == 0) context.go('/home');
        if (i == 1) context.go('/activity');
        if (i == 2) context.go('/profile');
      },
      indicatorColor: HomeScreen._accentYellow.withOpacity(.35),
      destinations: const [
        NavigationDestination(icon: Icon(Icons.home_rounded), label: 'Home'),
        NavigationDestination(icon: Icon(Icons.local_activity_rounded), label: 'Activity'),
        NavigationDestination(icon: Icon(Icons.person_rounded), label: 'Profile'),
      ],
    );
  }
}
