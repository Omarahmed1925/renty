import 'package:flutter/material.dart';
import '../widgets/car_item_widget.dart';

class CarsListScreen extends StatelessWidget {
  final String categoryTitle;
  final List<String> cars;

  const CarsListScreen({
    super.key,
    required this.categoryTitle,
    required this.cars,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(categoryTitle),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
      ),
      body: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: cars.length,
        separatorBuilder: (_, __) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          final carName = cars[index];
          // Alternate between available car images
          final imagePath = index.isEven
              ? 'assets/images/cars/tesla_model_3.jpg'
              : 'assets/images/cars/bmw_x5.jpg';
          
          return CarItemWidget(
            carName: carName,
            imagePath: imagePath,
            onTap: () {
              // Handle car selection
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Selected: $carName'),
                  duration: const Duration(seconds: 1),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
