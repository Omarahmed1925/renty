import 'package:flutter/material.dart';
import '../widgets/car_category_card.dart';
import 'cars_list_screen.dart';
import '../../../models/car_data.dart';

class CarsScreen extends StatelessWidget {
  const CarsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Car Categories'),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: GridView.count(
          crossAxisCount: 2,
          crossAxisSpacing: 16,
          mainAxisSpacing: 16,
          children: [
            CarCategoryCard(
              title: 'Economy',
              icon: Icons.attach_money,
              backgroundColor: Colors.green.shade50,
              iconColor: Colors.green,
              onTap: () => _navigateToCategory(
                context,
                'Economy Cars',
                CarData.economyCars,
              ),
            ),
            CarCategoryCard(
              title: 'Luxury',
              icon: Icons.diamond,
              backgroundColor: Colors.purple.shade50,
              iconColor: Colors.purple,
              onTap: () => _navigateToCategory(
                context,
                'Luxury Cars',
                CarData.luxuryCars,
              ),
            ),
            CarCategoryCard(
              title: 'SUV',
              icon: Icons.directions_car,
              backgroundColor: Colors.blue.shade50,
              iconColor: Colors.blue,
              onTap: () => _navigateToCategory(
                context,
                'SUV Cars',
                CarData.suvCars,
              ),
            ),
            CarCategoryCard(
              title: 'Electric',
              icon: Icons.electric_car,
              backgroundColor: Colors.orange.shade50,
              iconColor: Colors.orange,
              onTap: () => _navigateToCategory(
                context,
                'Electric Cars',
                CarData.electricCars,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _navigateToCategory(
    BuildContext context,
    String title,
    List<String> cars,
  ) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => CarsListScreen(
          categoryTitle: title,
          cars: cars,
        ),
      ),
    );
  }
}
