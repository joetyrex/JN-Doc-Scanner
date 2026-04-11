<div align="center">
  <h1>📸 DocScanner - Ultimate Offline Document Scanner</h1>
  <p>
    <b>A high-performance, fully offline Document Scanner & PDF Creator Android app built with Flutter.</b><br>
    <i>The perfect open-source alternative to CamScanner, with zero ads, zero trackers, and 100% local processing.</i>
  </p>

  [![Flutter](https://img.shields.io/badge/Flutter-%2302569B.svg?style=for-the-badge&logo=Flutter&logoColor=white)](https://flutter.dev/)
  [![Dart](https://img.shields.io/badge/dart-%230175C2.svg?style=for-the-badge&logo=dart&logoColor=white)](https://dart.dev/)
  [![Riverpod](https://img.shields.io/badge/Riverpod-State%20Management-blueviolet?style=for-the-badge)](https://riverpod.dev/)
  [![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg?style=for-the-badge)](https://opensource.org/licenses/MIT)
  [![Platform](https://img.shields.io/badge/Platform-Android-green?style=for-the-badge&logo=android)](https://www.android.com/)
  
  <p align="center">
    <a href="#-features">Features</a> •
    <a href="#-tech-stack">Tech Stack</a> •
    <a href="#-architecture">Architecture</a> •
    <a href="#-installation">Installation</a> •
    <a href="#-contributing">Contributing</a>
  </p>
</div>

---

## 🚀 Why DocScanner?

Looking for a **Flutter document scanner**, **offline PDF creator**, or an **open-source CamScanner alternative**? **DocScanner** provides all the core features you need to digitize your paperwork securely.

It is designed with privacy as the absolute priority. There is **no internet permission** requested. Everything—from **Edge Detection** and **Perspective Correction** to **OCR (Optical Character Recognition)**—runs locally on your device.

## 🎯 Features

### 📷 Smart Document Scanning
- **Real-Time Edge Detection:** Visual overlays detect document boundaries automatically.
- **Auto-Capture & Manual Mode:** Intelligent detection for fast scanning or manual precision.
- **Multi-Page Support:** Seamlessly scan massive documents in a single continuous session.

### ✂️ Advanced Image Processing
- **Perspective Correction:** Flatten and straighten documents automatically.
- **Precise Cropping:** Manual corner adjustment for pixel-perfect framing.
- **Custom DSP Filters:** 
  - 🎨 *Magic Color* (CamScanner-style enhancement)
  - ⬛ *Black & White* (High-contrast for text)
  - ⬜ *Grayscale*
  - 🪄 *Auto Enhance*
  - 🖼️ *Original*

### 📄 PDF Generation & Management
- **High-Quality PDF Creation:** Combine multiple image scans into a single, optimized PDF.
- **Adjustable Quality:** Choose between Low, Medium, and High compression based on your storage needs.
- **Complete Page Management:** Reorder, retake, or delete pages easily.

### 🔍 Offline OCR (Text Recognition)
- **Built-in Google ML Kit:** Extract text instantly without internet access.
- **Copy & Share:** Quickly copy extracted text to your clipboard or share it to other apps.

### 🗂️ Local Organization & Storage
- **Folder Support:** Keep your receipts, notes, and ID cards organized.
- **Lightning-Fast Search:** Full-text search across all document names using SQLite.
- **Favorites:** Pin important documents for instant access.

### 🔐 100% Private & Offline Guarantee
- **No Internet Required:** Explicitly strictly local. 
- **Zero Cloud APIs:** Your sensitive documents never leave your phone.
- **No Data Collection:** Absolutely no telemetry, analytics, or ads.

---

## 🛠️ Tech Stack

- **Framework:** Flutter (>=3.10.0)
- **Language:** Dart (^3.11.0)
- **State Management:** Riverpod (`flutter_riverpod`, `riverpod_annotation`)
- **Local Database:** SQLite (`sqflite`)
- **Camera & Image Engine:** `camera`, `image`, `photo_view`
- **PDF & Printing:** `pdf`, `printing`
- **OCR:** `google_mlkit_text_recognition`
- **Animations:** `flutter_animate`, `lottie`

## 🏗️ Clean Architecture

Built with a scalable **Clean Architecture + MVVM** design pattern, ensuring high separation of concerns and testability.

```text
lib/
 ├── config/                    # Dependency injection & App Settings
 ├── core/                      # Utilities, constants, exceptions, routing
 ├── data/                      # Repositories implementations, local SQLite DB
 ├── domain/                    # Entities, Repositories Interfaces, UseCases
 ├── features/                  # Feature Modules (Scanner, Editor, PDF Viewer, OCR, Home)
 ├── presentation/              # Riverpod Providers, Theme, Global Widgets
 └── utils/                     # Helper functions
```

---

## ⚙️ Installation & Setup

1. **Clone the repository:**
   ```bash
   git clone https://github.com/sxxdgaf/doc_scanner.git
   cd doc_scanner
   ```

2. **Install dependencies:**
   ```bash
   flutter pub get
   ```

3. **Run code generation (for Riverpod & Freezed):**
   ```bash
   dart run build_runner build -d
   ```

4. **Run the app:**
   ```bash
   flutter run
   ```

## 🤝 Contributing

Contributions are what make the open source community such an amazing place to learn, inspire, and create. Any contributions you make are **greatly appreciated**.

1. Fork the Project
2. Create your Feature Branch (`git checkout -b feature/AmazingFeature`)
3. Commit your Changes (`git commit -m 'Add some AmazingFeature'`)
4. Push to the Branch (`git push origin feature/AmazingFeature`)
5. Open a Pull Request

## 📜 License

Distributed under the MIT License. See `LICENSE` for more information.

---
<div align="center">
  <i>Developed with ❤️ for a more private digital world.</i><br>
  <b>Keywords:</b> Flutter Scanner App, Offline PDF Maker, Open Source CamScanner, Flutter OCR, Riverpod Architecture.
</div>