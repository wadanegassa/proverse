import 'package:flutter/material.dart';

class AppGradients {
  static LinearGradient get accent => const LinearGradient(
        colors: [Color(0xFF0F172A), Color(0xFF4F46E5)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      );

  static LinearGradient get surface => LinearGradient(
        colors: [
          Colors.white.withOpacity(0.12), // white12 (approx 12% opacity)
          Colors.white.withOpacity(0.05), // white05 (approx 5% opacity)
        ],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      );

  static const LinearGradient glass = LinearGradient(
    colors: [
      Colors.white,
      Colors.white,
    ],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static Color getBackgroundColor(Brightness brightness) {
    return brightness == Brightness.dark 
        ? const Color(0xFF020617) // Deep Midnight
        : const Color(0xFFF8FAFC); // Clean Slate Gray
  }

  static LinearGradient getNodeGradient(Color baseColor, Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    return LinearGradient(
      colors: [
        baseColor.withOpacity(isDark ? 0.25 : 0.15),
        baseColor.withOpacity(isDark ? 0.1 : 0.05),
      ],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    );
  }
}

class AppShadows {
  static List<BoxShadow> soft(Color color) => [
        BoxShadow(
          color: color.withOpacity(0.06),
          blurRadius: 30,
          offset: const Offset(0, 10),
        ),
      ];

  static List<BoxShadow> sharp(Color color) => [
        BoxShadow(
          color: color.withOpacity(0.1),
          blurRadius: 50,
          offset: const Offset(0, 20),
        ),
      ];

  static List<BoxShadow> glass(Brightness brightness) => [
        BoxShadow(
          color: Colors.black.withOpacity(0.04),
          blurRadius: 32,
          offset: const Offset(0, 16),
        ),
      ];
}

class AppBlur {
  static const double low = 4.0;
  static const double medium = 12.0;
  static const double high = 24.0;
}

class AppMetrics {
  // Node Dimensions
  static const double nodeWidth = 240.0;
  static const double nodeMinHeight = 70.0;
  static const double nodeExpandedHeight = 140.0;
  
  // Canvas & Grid
  static const double canvasSize = 5000.0;
  static const double gridSpacing = 40.0;
  
  // Layout Cleanup
  static const double cleanupStartX = 2300.0;
  static const double cleanupStartY = 2300.0;
  static const double cleanupSpacingX = 300.0;
  static const double cleanupSpacingY = 220.0;
  
  // Interaction
  static const double portSize = 24.0;
  static const double portHitboxExpansion = 8.0;
}
