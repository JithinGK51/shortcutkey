# Keyboard Shortcuts Manager

<div align="center">

![Flutter](https://img.shields.io/badge/Flutter-3.7+-02569B?logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-3.7+-0175C2?logo=dart&logoColor=white)
![License](https://img.shields.io/badge/License-MIT-green)
![Platform](https://img.shields.io/badge/Platform-Android-blue)

**A professional, highly-interactive Flutter application for managing keyboard shortcuts with rich cards, beautiful animations, and advanced features.**

[Features](#-features) • [Screenshots](#-screenshots) • [Installation](#-installation) • [Usage](#-usage) • [Contributing](#-contributing)

</div>

---

## ✨ Features

### 🎨 Design & UI
- **Polished Material Design 3** interface with custom color scheme
- **Gradient backgrounds** with smooth transitions
- **Rich shortcut cards** with images, descriptions, and links
- **Chat-style home screen** with message bubble animations
- **Animated drawer** with 3-layer parallax effects
- **Smooth micro-interactions** throughout the app

### ✨ Animations
- **Shared element transitions** (Hero animations) for images
- **Staggered list animations** for smooth list loading
- **Scale and slide transitions** for modals
- **Favorite button** with particle burst effects
- **Page transitions** with custom curves and durations

### 📱 Screens
1. **Home Screen** - Chat-style interface with search and shortcut display
2. **Create/Edit Screen** - Full-featured shortcut editor with image upload
3. **List Screen** - Grid and list views with sorting options
4. **Settings Screen** - Comprehensive app configuration
5. **Export/Import Screen** - Data backup and restore functionality
6. **Image Lightbox** - Full-screen image viewer with pinch-to-zoom

### 🗄️ Data Management
- **SQLite database** for fast local storage
- **Chunked description storage** for large content
- **Full-text search** with inverted index
- **Image thumbnail generation** for performance
- **Export/Import** in JSON, CSV, and IFC formats

### ♿ Accessibility
- **Large tap targets** option
- **Reduced motion** mode
- **High contrast** color scheme
- **Semantic labels** for screen readers
- **Dynamic type** support

### 🎯 Performance
- **Lazy loading** for lists
- **Image caching** with thumbnails
- **Background indexing** using isolates
- **Optimistic UI updates**
- **Efficient database queries**

## 🎨 Color Theme

- **Primary**: `#234CA6` (rgb(35,76,166))
- **Background**: `#101326` (rgb(16,19,38))
- **Accent**: `#F4C542`

## 📦 Dependencies

### Core
- `provider` - State management
- `sqflite` - Local database
- `path_provider` - File system access
- `shared_preferences` - Settings storage

### UI & Animations
- `flutter_spinkit` - Loading indicators
- `animations` - Material animations
- `flutter_animate` - Declarative animations
- `flutter_staggered_animations` - List animations
- `shimmer` - Loading placeholders

### Image Handling
- `image_picker` - Image selection
- `cached_network_image` - Image caching
- `photo_view` - Image viewer
- `image` - Image processing

### File Operations
- `file_picker` - File selection
- `share_plus` - File sharing
- `archive` - Archive handling
- `crypto` - Encryption

### Utilities
- `uuid` - Unique ID generation
- `haptic_feedback` - Haptic feedback
- `url_launcher` - URL handling
- `intl` - Internationalization

## 🚀 Installation

### Prerequisites
- Flutter SDK (3.7.2 or higher)
- Dart SDK
- Android Studio / VS Code with Flutter extensions

### Steps

1. **Clone the repository**
   ```bash
   git clone https://github.com/JithinGK51/shortcutkey.git
   cd shortcutkey
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Run the app**
   ```bash
   flutter run
   ```

4. **Build for release**
   ```bash
   # Android APK
   flutter build apk --release
   
   # Android App Bundle (for Play Store)
   flutter build appbundle --release
   ```

## 📖 Usage

### Creating a Shortcut
1. Tap the `+` button in the app bar
2. Add an image (optional)
3. Enter title and shortcut key
4. Add description (supports large text)
5. Add links and tags
6. Save

### Searching
- Type in the search field on the home screen
- Results appear as animated cards
- Tap image to view full-screen

### Managing Shortcuts
- Access via drawer menu
- Toggle between grid and list views
- Sort by alphabet, special characters, or numbers
- Favorite shortcuts for quick access

### Export/Import
- Export shortcuts in JSON, CSV, or IFC format
- Import from previously exported files
- Progress indicators show during operations

## 📁 Project Structure

```
lib/
├── main.dart                    # App entry point
├── models/                      # Data models
│   └── shortcut_key.dart
├── providers/                   # State management
│   ├── shortcut_provider.dart
│   └── settings_provider.dart
├── services/                    # Business logic
│   ├── database_service.dart
│   └── storage_service.dart
├── screens/                     # App screens
│   ├── home_screen.dart
│   ├── create_shortcut_screen.dart
│   ├── shortcut_list_screen.dart
│   ├── settings_screen.dart
│   ├── export_import_screen.dart
│   └── image_lightbox_screen.dart
├── widgets/                     # Reusable widgets
│   ├── animated_app_bar.dart
│   ├── shortcut_card.dart
│   ├── animated_drawer_widget.dart
│   └── favorite_button.dart
├── theme/                       # Theming
│   └── app_theme.dart
└── utils/                       # Utilities
    ├── haptic_utils.dart
    └── constants.dart
```

## 🔧 Configuration

### Android
- Minimum SDK: 21
- Target SDK: 34
- NDK Version: 27.0.12077973
- Java Version: 11

## 🎯 Performance Tips

- Large descriptions are automatically chunked
- Images are cached with thumbnails
- Search uses an inverted index for fast queries
- Lists use lazy loading for smooth scrolling

## ♿ Accessibility

Enable accessibility features in Settings:
- **Large Tap Targets**: Increases touch target size
- **Reduced Motion**: Disables non-essential animations
- **Haptic Feedback**: Toggle vibration feedback

## 🤝 Contributing

Contributions are welcome! Please feel free to submit a Pull Request.

1. Fork the repository
2. Create your feature branch (`git checkout -b feature/AmazingFeature`)
3. Commit your changes (`git commit -m 'Add some AmazingFeature'`)
4. Push to the branch (`git push origin feature/AmazingFeature`)
5. Open a Pull Request

## 📝 License

This project is licensed under the MIT License - see the LICENSE file for details.

## 👨‍💻 Author

**JithinGK51**

- GitHub: [@JithinGK51](https://github.com/JithinGK51)

## 🙏 Acknowledgments

- Flutter team for the amazing framework
- All package maintainers for their excellent work
- Material Design team for design guidelines

## 📱 Screenshots

_Add screenshots here when available_

---

<div align="center">

**Made with ❤️ using Flutter**

⭐ Star this repo if you find it helpful!

</div>
