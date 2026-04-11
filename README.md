# DocScanner - Offline Document Scanner App

A high-performance, fully offline document scanner Android app built with Flutter that replicates core features of CamScanner, with a clean, minimal UI and strong architecture.

## 🎯 Features

### 📷 Document Scanning
- **Camera Integration**: Real-time camera preview with document detection overlay
- **Auto-capture**: Intelligent document detection (manual capture available)
- **Edge Detection**: Visual overlay with corner markers for precise document alignment
- **Multi-page Support**: Scan multiple pages in a single session

### ✂️ Image Processing
- **Perspective Correction**: Automatic document flattening and correction
- **Edge Detection**: Sobel-based edge detection algorithm
- **Manual Adjustments**: Corner point adjustment for precision

### 🎨 Image Enhancement Filters
- **Original**: Unmodified scan
- **Auto Enhance**: Smart contrast and sharpness improvement
- **Black & White**: High-contrast binary image
- **Grayscale**: Classic grayscale conversion
- **Magic Color**: Enhanced color reproduction (CamScanner-style)

### 📄 PDF Generation
- **Multi-page PDFs**: Combine multiple scans into single PDF
- **Quality Control**: Low, Medium, High quality options
- **Page Management**: Reorder, delete pages
- **Offline Generation**: 100% local, no cloud processing

### 🗂️ Local Storage System
- **SQLite Database**: Fast metadata storage and querying
- **File-based Storage**: Scans stored locally on device
- **Folder Organization**: Organize documents in folders
- **Search**: Full-text search across document names
- **Favorites**: Mark important documents

### 🔍 OCR (Offline Text Recognition)
- **Google ML Kit**: Fully offline text recognition
- **Copy/Export**: Extract and share text
- **Confidence Score**: Visual indicator of OCR quality

### 📤 Sharing & Export
- **Share PDF**: Share via WhatsApp, email, etc.
- **Export Formats**: PDF, JPEG
- **System Share Sheet**: Native Android sharing

### 🔐 Privacy & Offline Guarantee
- **No Internet Required**: Explicitly removed internet permission
- **Local Processing**: All image processing on-device
- **No Cloud APIs**: Zero data leaves your device
- **No API Keys**: Works out of the box

## 🏗️ Architecture

Built with **Clean Architecture** + **MVVM** pattern using **Riverpod** for state management.

```
lib/
 ├── core/                      # Utilities, constants, exceptions
 ├── features/
 │    ├── scanner/              # Camera & scanning
 │    ├── editor/               # Image editing & filters
 │    ├── pdf_viewer/           # PDF preview & generation
 │    ├── ocr/                  # OCR text extraction
 │    └── home/                 # Home screen & document list
 ├── data/
 │    ├── repositories/         # Data repository implementations
 │    └── local_db/             # SQLite database helper
 ├── domain/
 │    ├── entities/             # Business entities
 │    ├── repositories/         # Repository interfaces
 │    └── usecases/             # Application use cases
 ├── presentation/
 │    ├── providers/            # Riverpod state management
 │    ├── theme/                # App theming
 │    └── widgets/              # Shared widgets
 ├── config/                    # Dependency injection
 └── utils/                     # Utility functions
```

### State Management
- **Riverpod**: Type-safe, compile-time checked state management
- **StateNotifier**: Complex state transitions
- **StateProvider**: Simple UI state

### Key Design Patterns
- Repository Pattern for data abstraction
- Use Case pattern for business logic
- Dependency Injection via Riverpod providers
- Factory pattern for entity creation

## 📱 Screens

1. **Home Screen**: Document list with search, favorites, and folders
2. **Camera Scanner**: Real-time preview with edge detection overlay
3. **Editor**: Filter selection, crop, rotate, and adjustments
4. **PDF Preview**: Multi-page preview with quality selector
5. **OCR Result**: Extracted text with copy/share functionality

## ⚡ Performance

- **Fast Processing**: <1-2 seconds per scan
- **Isolates**: Heavy image processing in background threads
- **Memory Optimization**: Efficient image handling
- **Lazy Loading**: Documents loaded on-demand
- **Thumbnail Generation**: Optimized preview images

## 🔧 Tech Stack

- **Framework**: Flutter 3.41.1+
- **Language**: Dart 3.11.0+
- **State Management**: Flutter Riverpod 2.6+
- **Camera**: camera 0.10+
- **Image Processing**: image 4.3+ (custom filters)
- **PDF Generation**: pdf 3.12+
- **Database**: sqflite 2.4+
- **OCR**: google_mlkit_text_recognition 0.13+
- **Permissions**: permission_handler 11.4+
- **Sharing**: share_plus 9.0+
- **Image Viewer**: photo_view 0.15+
- **Animations**: flutter_animate 4.5+

## 🚀 Getting Started

### Prerequisites
- Flutter SDK 3.10.0 or higher
- Dart 3.11.0 or higher
- Android Studio / VS Code
- Android SDK (API 21+)

### Installation

1. **Clone the repository**
   ```bash
   git clone <repository-url>
   cd doc_scanner
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Add Font Files** (Optional but recommended)
   
   Download Inter font from [Google Fonts](https://fonts.google.com/specimen/Inter) and add to `assets/fonts/`:
   - Inter-Regular.ttf
   - Inter-Medium.ttf
   - Inter-SemiBold.ttf
   - Inter-Bold.ttf

4. **Run the app**
   ```bash
   flutter run
   ```

### Building APK

**Standard APK:**
```bash
flutter build apk
```

**Split per ABI (smaller APKs):**
```bash
flutter build apk --split-per-abi
```

This generates:
- `app-armeabi-v7a-release.apk` (32-bit)
- `app-arm64-v8a-release.apk` (64-bit)
- `app-x86_64-release.apk` (x86)

Output location: `build/app/outputs/flutter-apk/`

## 🧪 Testing

### Run Unit Tests
```bash
flutter test test/unit_tests/
```

### Run Integration Tests
```bash
flutter test integration_test/
```

### Run All Tests
```bash
flutter test
```

## 🎨 UI/UX Features

- **Dark/Light Mode**: Automatic theme switching based on system settings
- **Smooth Animations**: Fade, slide, and scale animations using flutter_animate
- **Material Design 3**: Modern, clean UI components
- **Responsive Layout**: Adapts to different screen sizes
- **Accessibility**: High contrast, large touch targets

## 📦 Project Structure Details

### Core (`lib/core/`)
- `constants.dart`: App-wide constants
- `exceptions.dart`: Custom exception classes
- `types.dart`: Type definitions and enums

### Domain Layer (`lib/domain/`)
- `entities/`: Business entities (ScannedDocument, DocumentFolder, OcrResult)
- `repositories/`: Abstract repository interfaces
- `usecases/`: Application use cases following single responsibility principle

### Data Layer (`lib/data/`)
- `repositories/`: Concrete repository implementations
- `local_db/`: SQLite database helper and schema

### Presentation Layer (`lib/presentation/`)
- `providers/`: Riverpod state management providers
- `theme/`: Light and dark theme configuration
- `screens/`: Top-level screen widgets
- `widgets/`: Reusable UI components

### Features (`lib/features/`)
Feature-based organization with presentation, domain, and data subfolders for each feature module.

## 🔐 Security & Privacy

- **No Internet Permission**: Explicitly removed from AndroidManifest.xml
- **Local Storage Only**: All data stays on device
- **No Analytics**: Zero tracking or telemetry
- **No Third-party Services**: Fully self-contained
- **Permission Handling**: Runtime permission requests for camera and storage

## 🎯 Roadmap / Future Enhancements

- [ ] Batch scanning mode
- [ ] Auto document detection using ML
- [ ] Signature overlay (draw/sign)
- [ ] Watermark option
- [ ] Smart cropping suggestions
- [ ] QR code scanning
- [ ] Business card scanning
- [ ] Table detection in documents
- [ ] Advanced PDF editing
- [ ] Cloud backup (optional, with user consent)

## 📝 Dependencies

All dependencies are open-source and free to use. No paid APIs or services required.

See `pubspec.yaml` for complete dependency list.

## 🤝 Contributing

Contributions are welcome! Please feel free to submit a Pull Request.

## 📄 License

This project is open-source and available under the MIT License.

## 🙏 Acknowledgments

- Inspired by CamScanner's core features
- Material Design guidelines
- Flutter community packages

## 📧 Support

For issues, questions, or suggestions, please open a GitHub issue.

---

**Built with ❤️ using Flutter**

*Fully offline, fully private, fully free.*
