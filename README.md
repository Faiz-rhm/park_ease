# 🎫 ParkEase - Dubai Frame Ticket Booking App

A modern, production-ready Flutter application for booking tickets to the Dubai Frame attraction. Built with Clean Architecture, Riverpod state management, and Material 3 design.

## 📱 Features

- **Home Screen** - Attraction details with hero section, gallery, and booking CTA
- **Booking Screen** - Date picker, time slot selection, ticket counter, and visitor form
- **Payment Screen** - Order summary and payment confirmation with confetti animation
- **Ticket Screen** - QR code generation, ticket sharing, and calendar integration
- **My Tickets** - View all booked tickets with upcoming/past status
- **Offline Support** - Complete local data persistence using Hive
- **Modern UI/UX** - Material 3 design with smooth animations

## 🏗️ Architecture

This project follows **Clean Architecture** principles with clear separation of concerns:

```
lib/
├── core/           # Constants, themes, utils, failures
├── domain/         # Entities, repositories (interfaces), use cases
├── data/           # Models, repositories (implementations), local data source
└── presentation/   # Providers, widgets, screens, routing
```

## 🛠️ Setup Instructions

### Prerequisites

- **Flutter SDK** 3.19+ (with Dart 3.3+)
- **Android Studio** or **VS Code** with Flutter extensions
- **Xcode** (for iOS development on macOS)
- **Git** for version control

### Step 1: Clone the Repository

```bash
git clone <repository-url>
cd part_ticket
```

### Step 2: Install Dependencies

```bash
flutter pub get
```

### Step 3: Generate Hive Adapters (if needed)

The project uses Hive for local storage. Adapters are already generated, but if you need to regenerate:

```bash
flutter pub run build_runner build --delete-conflicting-outputs
```

### Step 4: Run the App

#### For Web (Chrome)
```bash
flutter run -d chrome
```

#### For Android
```bash
flutter run -d android
```

#### For iOS (macOS only)
```bash
flutter run -d ios
```

#### For a specific device
```bash
flutter devices                    # List available devices
flutter run -d <device-id>        # Run on specific device
```

### Step 5: Build for Production

#### Android APK
```bash
flutter build apk --release
```

#### Android App Bundle
```bash
flutter build appbundle --release
```

#### iOS
```bash
flutter build ios --release
```

#### Web
```bash
flutter build web --release
```

## 📦 Dependencies

### Core Dependencies
- **flutter_riverpod** ^2.4.9 - State management
- **go_router** ^12.1.3 - Navigation and routing
- **hive** ^2.2.3 - Local database
- **qr_flutter** ^4.1.0 - QR code generation
- **share_plus** ^7.2.1 - Share functionality
- **confetti** ^0.7.0 - Celebration animations
- **google_fonts** ^6.1.0 - Custom typography

See `pubspec.yaml` for the complete list of dependencies.

## 🧪 Testing

Run all tests:
```bash
flutter test
```

Run tests with coverage:
```bash
flutter test --coverage
```

## 📁 Project Structure

```
lib/
├── core/
│   ├── constants/     # App constants, asset paths, route names
│   ├── themes/        # Material 3 theme configuration
│   ├── utils/         # Validators, formatters, extensions
│   └── failures/      # Error handling classes
├── domain/
│   ├── entities/     # Business entities (Ticket, Attraction, etc.)
│   ├── repositories/ # Repository interfaces
│   └── use_cases/    # Business logic (BookTicket, GenerateQR, etc.)
├── data/
│   ├── models/       # Data transfer objects
│   ├── repositories/ # Repository implementations
│   └── local/        # Hive database operations
└── presentation/
    ├── providers/    # Riverpod providers
    ├── widgets/      # Reusable UI components
    ├── screens/      # App screens (Home, Booking, Payment, Ticket)
    └── routing/      # GoRouter configuration
```

## 🎨 Design System

- **Primary Color**: `#0288D1` (Blue)
- **Theme**: Material 3 with dynamic color scheme
- **Typography**: Plus Jakarta Sans (Google Fonts)
- **Design Language**: Modern, clean, with smooth animations

## 🔧 Configuration

### App Name
- **Package Name**: `parkease`
- **Display Name**: `ParkEase`
- **Description**: Dubai Frame Ticket Booking Application

### Assets
Place your images in:
- `assets/images/` - App images (hero, gallery, logo)
- `assets/animations/` - Lottie animation files (optional)

## 🐛 Troubleshooting

### Issue: Dependencies not installing
```bash
flutter clean
flutter pub get
```

### Issue: Build errors
```bash
flutter clean
flutter pub get
flutter pub run build_runner build --delete-conflicting-outputs
```

### Issue: Hive adapter errors
```bash
flutter pub run build_runner build --delete-conflicting-outputs
```

### Issue: Android SDK not found
1. Install Android Studio
2. Open Android Studio → SDK Manager
3. Install Android SDK Platform and Build Tools
4. Run: `flutter doctor --android-licenses`

## 📝 Development Notes

- **State Management**: Riverpod with StateNotifierProvider and FutureProvider
- **Local Storage**: Hive (no backend/API calls)
- **Navigation**: GoRouter with custom page transitions
- **Validation**: Comprehensive form validation with clear error messages
- **Offline First**: All data persists locally, works completely offline

## 🚀 Features in Detail

### Booking Flow
1. Select visit date (horizontal date picker)
2. Choose time slot (grid with availability status)
3. Select number of tickets (animated counter)
4. Enter visitor details (name, email)
5. Review and confirm payment
6. Receive ticket with QR code

### Slot Management
- Slots are marked as "Sold Out" once booked
- Real-time availability updates
- Visual indicators (Available/Limited/Sold Out)

### Ticket Management
- View all tickets in "My Tickets" section
- Share tickets via native share dialog
- Add to calendar functionality
- QR code for entry validation

## 📄 License

This project is private and not licensed for public use.

## 👥 Contributing

This is a private project. For contributions, please contact the project maintainer.

## 📞 Support

For issues or questions, please open an issue in the repository or contact the development team.

---

**Built with ❤️ using Flutter**
