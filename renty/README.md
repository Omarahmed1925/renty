# Renty - Car Rental App

A Flutter-based car rental application with organized architecture and car category management.

## Project Structure

```
lib/
├── models/                    # Data models
│   ├── car_data.dart         # Static car lists by category
│   ├── car_category.dart     # Car category model
│   └── models.dart           # Barrel file for models
├── features/                  # Feature-based organization
│   ├── auth/                 # Authentication features
│   ├── cars/                 # Car management features
│   │   ├── screens/          # Car-related screens
│   │   │   ├── cars_screen.dart      # Main cars screen with categories
│   │   │   └── cars_list_screen.dart # Cars list for specific category
│   │   ├── widgets/          # Reusable car widgets
│   │   │   ├── car_category_card.dart # Category selection cards
│   │   │   └── car_item_widget.dart  # Individual car display
│   │   ├── cars.dart         # Barrel file for cars feature
│   │   └── index.dart        # Clean import file
│   ├── home/                 # Home screen and navigation
│   └── onboarding/           # Onboarding flow
├── app_router.dart           # Application routing
├── main.dart                 # App entry point
└── theme.dart                # App theming
```

## Features

### Car Categories
- **Economy Cars**: Budget-friendly vehicles (Toyota Corolla, Honda Civic, etc.)
- **Luxury Cars**: Premium vehicles (Mercedes-Benz S-Class, BMW 7 Series, etc.)
- **SUV Cars**: Sport utility vehicles (Toyota RAV4, Honda CR-V, etc.)
- **Electric Cars**: Electric vehicles (Tesla models, Nissan Leaf, etc.)

### Functionality
- Browse cars by category
- View detailed car lists for each category
- Responsive grid layout for category selection
- Clean separation of concerns with organized file structure
- Static car data for consistent performance

## Navigation

- `/home` - Main home screen with categories and popular cars
- `/cars` - Car categories selection screen
- `/activity` - User activity and notifications
- `/profile` - User profile management

## Getting Started

1. Ensure Flutter is installed and configured
2. Clone the repository
3. Run `flutter pub get` to install dependencies
4. Run `flutter run` to start the application

## Architecture

The app follows a feature-based architecture where:
- Each feature is self-contained with its own screens, widgets, and logic
- Models are centralized and reusable across features
- Navigation is handled through GoRouter for clean routing
- Widgets are modular and reusable for better maintainability
