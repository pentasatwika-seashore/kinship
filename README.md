# Kinship – Flutter E-Commerce Application

Kinship is a simple e-commerce mobile application developed using Flutter and Dart. It allows users to browse products, view product details, add items to their cart, place orders, and track their order history through a clean and user-friendly interface.

This project was developed as part of a Flutter development assignment to demonstrate mobile application development, UI design, state management, and basic e-commerce functionality.

## Features

- **Product Browsing:** View available products on the home screen.
- **Search and Categories:** Find products using search and category filters.
- **Product Details:** View individual product information.
- **Shopping Cart:** Add products, update quantities, and remove items.
- **Checkout:** Review the order summary, delivery details, and total amount.
- **Payment Options:** Choose UPI or Cash on Delivery. UPI payment is simulated for demonstration purposes.
- **Order Confirmation:** View confirmation after placing an order.
- **Order History:** Access previously placed orders and their details.
- **Local Data Storage:** Preserve relevant cart and order information locally.

## Technology Stack

| Technology | Purpose |
|---|---|
| Flutter | Mobile application development |
| Dart | Programming language |
| Material Design | User interface |
| Shared Preferences | Local data persistence |
| Git & GitHub | Version control and source code hosting |

## Project Structure

```text
kinship/
├── android/
├── assets/
│   └── images/
├── lib/
│   ├── core/
│   ├── features/
│   └── main.dart
├── test/
├── pubspec.yaml
└── README.md
```

## Getting Started

### Prerequisites

- Flutter SDK
- Dart SDK
- Android Studio or Visual Studio Code
- Android Emulator or Android device

### Installation

1. Clone this repository:

```bash
git clone https://github.com/pentasatwika-seashore/kinship.git
```

2. Navigate to the project directory:

```bash
cd kinship
```

3. Install the required dependencies:

```bash
flutter pub get
```

4. Run the application:

```bash
flutter run
```

## Running Tests

To run the project tests, execute:

```bash
flutter test
```

## Building APK

To generate the Android release APK:

```bash
flutter build apk --release
```

The generated APK can be found at:

```text
build/app/outputs/flutter-apk/app-release.apk
```

## Future Improvements

- Integration with a real payment gateway.
- Backend and database integration.
- User authentication and profile management.
- Live order tracking.
- Product reviews and ratings.

## Developer

**Project Name:** Kinship – E-Commerce Application  
**Framework:** Flutter  
**Language:** Dart  
**GitHub Repository:** https://github.com/pentasatwika-seashore/kinship

---

This project was developed as a practical learning experience to improve my Flutter development skills and understand the workflow of building a functional e-commerce application.
