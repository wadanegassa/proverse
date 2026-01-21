# ProVerse 🌌

**ProVerse** is a modern, visually stunning mind-mapping and note-taking application built with Flutter. It reimagines notes as a "universe" where ideas are nodes connected in an infinite space, allowing for non-linear thinking and creative brainstorming.

---

## ✨ Features

- **Infinite Canvas**: Navigate a boundless space to map out your thoughts without constraints.
- **Dynamic Node System**: Create, edit, and link nodes with a fluid, interactive interface.
- **Animated Connections**: Beautifully animated "flow" lines that visualize the relationships between your ideas.
- **Nebula Background**: A dynamic, interactive background that makes the workspace feel alive.
- **Offline First**: All data is persisted locally using Isar, ensuring your notes are always available.
- **Material 3 Design**: A premium UI with dark mode support and smooth micro-animations.

---

## 🛠️ Tech Stack & Tools

### Core Framework
- **[Flutter](https://flutter.dev/)**: For a high-performance, cross-platform experience.
- **[Dart](https://dart.dev/)**: The language powering the application logic.

### State Management
- **[Provider](https://pub.dev/packages/provider)**: Effortless state management and dependency injection.

### Data Layer
- **[Isar](https://isar.dev/)**: A super-fast, offline-first NoSQL database for Flutter.
- **[Path Provider](https://pub.dev/packages/path_provider)**: For reliable local file system access.

### UI & Animations
- **[Flutter Animate](https://pub.dev/packages/flutter_animate)**: Powering the smooth transitions and effects.
- **[Google Fonts](https://pub.dev/packages/google_fonts)**: Clean, professional typography (Outfit/Inter).
- **[Vector Math](https://pub.dev/packages/vector_math)**: Handling complex canvas calculations.

---

## 🚀 Getting Started

### Prerequisites

- Flutter SDK (latest stable)
- Dart SDK
- Android Studio / VS Code with Flutter extension

### Installation

1. Clone the repository:
   ```bash
   git clone https://github.com/your-repo/proverse.git
   ```
2. Navigate to the project directory:
   ```bash
   cd proverse
   ```
3. Install dependencies:
   ```bash
   flutter pub get
   ```
4. Run the code generator (for Isar):
   ```bash
   dart run build_runner build
   ```
5. Launch the app:
   ```bash
   flutter run
   ```

---

## 🏗️ Architecture

ProVerse follows a clean, provider-based architecture:
- `lib/data`: Models, repositories, and local database services.
- `lib/providers`: Domain logic and state management.
- `lib/widgets`: Modular UI components and custom painters.
- `lib/screens`: High-level page layouts.
