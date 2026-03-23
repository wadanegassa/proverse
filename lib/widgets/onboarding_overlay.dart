import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../utils/style_system.dart';

class OnboardingOverlay extends StatefulWidget {
  final VoidCallback onDismiss;
  const OnboardingOverlay({super.key, required this.onDismiss});

  @override
  State<OnboardingOverlay> createState() => _OnboardingOverlayState();
}

class _OnboardingOverlayState extends State<OnboardingOverlay> {
  int _step = 0;

  final List<OnboardingStep> _steps = [
    OnboardingStep(
      title: "Welcome to ProVerse",
      description: "Your professional thinking space. Organize your mind with architectural precision and high-fidelity mapping.",
      icon: Icons.hub_rounded,
      targetAlign: Alignment.center,
      spotlightBuilder: (size) => Rect.fromCenter(center: Offset(size.width / 2, size.height / 2), width: 340, height: 240),
    ),
    OnboardingStep(
      title: "The Infinite Canvas",
      description: "Double-tap anywhere to spawn a new node. Long-press and drag to move your thoughts through space.",
      icon: Icons.gesture_rounded,
      targetAlign: Alignment.center,
      showArrow: true,
      spotlightBuilder: (size) => Rect.fromCenter(center: Offset(size.width / 2, size.height / 2), width: 280, height: 180),
    ),
    OnboardingStep(
      title: "Intelligent Header",
      description: "Search your entire ProVerse, optimize layout, or analyze workspace metrics from this glass dashboard.",
      icon: Icons.analytics_outlined,
      targetAlign: Alignment.topCenter,
      offsetY: 80,
      showArrow: true,
      arrowRotation: 3.14159,
      spotlightBuilder: (size) => Rect.fromLTWH(20, 40, size.width - 40, 60),
    ),
    OnboardingStep(
      title: "Specialized Node Types",
      description: "Choose between Goals (Success Tracking), Tasks (Operations Hub), or Journals (Mood Logs).",
      icon: Icons.category_rounded,
      targetAlign: Alignment.bottomRight,
      offsetY: -110,
      offsetX: -100,
      showArrow: true,
      arrowRotation: -0.785,
      spotlightBuilder: (size) => Rect.fromLTWH(size.width - 250, size.height - 250, 200, 200),
    ),
    OnboardingStep(
      title: "4-Way Architectural Linking",
      description: "Tap any node to reveal 4 ports. Drag from any border to create beautiful, flowing connections.",
      icon: Icons.add_link_rounded,
      targetAlign: Alignment.center,
      offsetY: 80,
      showArrow: true,
      spotlightBuilder: (size) => Rect.fromCenter(center: Offset(size.width / 2, size.height / 2), width: 280, height: 180),
    ),
    OnboardingStep(
      title: "Focus Mode",
      description: "Isolate your thoughts and enter deep concentration by hiding all interface distractions.",
      icon: Icons.center_focus_strong_rounded,
      targetAlign: Alignment.topRight,
      offsetX: -100,
      offsetY: 80,
      showArrow: true,
      arrowRotation: 3.14159,
      spotlightBuilder: (size) => Rect.fromLTWH(size.width - 100, 40, 80, 60),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final step = _steps[_step];
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return LayoutBuilder(
      builder: (context, constraints) {
        final screenSize = constraints.biggest;
        final targetRect = step.spotlightBuilder?.call(screenSize) ?? Rect.zero;

        return Stack(
          children: [
            // Darkened Background with Spotlight
            GestureDetector(
              onTap: widget.onDismiss,
              child: CustomPaint(
                painter: SpotlightPainter(
                  targetRect: targetRect,
                  isDark: isDark,
                ),
                size: Size.infinite,
              ),
            ),

        // Hint UI
        Align(
          alignment: step.targetAlign,
          child: Transform.translate(
            offset: Offset(step.offsetX, step.offsetY),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (step.showArrow)
                  Transform.rotate(
                    angle: step.arrowRotation,
                    child: Icon(Icons.south_rounded, size: 40, color: const Color(0xFF4F46E5).withOpacity(0.8))
                      .animate(onPlay: (c) => c.repeat())
                      .slideY(begin: -0.5, end: 0, duration: 1.seconds, curve: Curves.easeInOut),
                  ),
                const SizedBox(height: 16),
                ClipRRect(
                  borderRadius: BorderRadius.circular(24),
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
                    child: Container(
                      width: 300,
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: isDark ? const Color(0xFF0F172A).withOpacity(0.9) : Colors.white.withOpacity(0.9),
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(
                          color: const Color(0xFF4F46E5).withOpacity(0.2),
                          width: 1.5,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFF4F46E5).withOpacity(0.1),
                            blurRadius: 30,
                            spreadRadius: -5,
                          ),
                        ],
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(step.icon, color: const Color(0xFF4F46E5), size: 32),
                          const SizedBox(height: 16),
                          Text(
                            step.title,
                            style: GoogleFonts.outfit(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: isDark ? Colors.white : Colors.black87,
                            ),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            step.description,
                            style: GoogleFonts.outfit(
                              fontSize: 14,
                              color: isDark ? Colors.white70 : Colors.black54,
                            ),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 24),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              TextButton(
                                onPressed: widget.onDismiss,
                                child: Text("SKIP", style: TextStyle(color: isDark ? Colors.white38 : Colors.black38, fontSize: 12, letterSpacing: 1)),
                              ),
                              ElevatedButton(
                                onPressed: () {
                                  if (_step < _steps.length - 1) {
                                    setState(() => _step++);
                                  } else {
                                    widget.onDismiss();
                                  }
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFF4F46E5),
                                  foregroundColor: Colors.white,
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                  elevation: 0,
                                ),
                                child: Text(_step == _steps.length - 1 ? "FINISH" : "NEXT"),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ).animate(key: ValueKey(_step)).fadeIn().scale(begin: const Offset(0.9, 0.9)),
              ],
            ),
          ),
        ),
            ],
          );
        },
      );
    }
}

class SpotlightPainter extends CustomPainter {
  final Rect targetRect;
  final bool isDark;

  SpotlightPainter({required this.targetRect, required this.isDark});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.black.withOpacity(0.6)
      ..style = PaintingStyle.fill;

    if (targetRect == Rect.zero) {
      canvas.drawRect(Offset.zero & size, paint);
      return;
    }

    // Combine outer rect with inner spotlight hole
    final path = Path.combine(
      PathOperation.difference,
      Path()..addRect(Offset.zero & size),
      Path()..addRRect(RRect.fromRectAndRadius(targetRect, const Radius.circular(24))),
    );

    canvas.drawPath(path, paint);

    // Draw glow around the hole
    final outlinePaint = Paint()
      ..color = const Color(0xFF4F46E5).withOpacity(0.3)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..maskFilter = const MaskFilter.blur(BlurStyle.outer, 10);
    
    canvas.drawRRect(RRect.fromRectAndRadius(targetRect, const Radius.circular(24)), outlinePaint);
  }

  @override
  bool shouldRepaint(covariant SpotlightPainter oldDelegate) => 
    oldDelegate.targetRect != targetRect || oldDelegate.isDark != isDark;
}

class OnboardingStep {
  final String title;
  final String description;
  final IconData icon;
  final Alignment targetAlign;
  final double offsetX;
  final double offsetY;
  final bool showArrow;
  final double arrowRotation;
  final Rect Function(Size)? spotlightBuilder;

  OnboardingStep({
    required this.title,
    required this.description,
    required this.icon,
    required this.targetAlign,
    this.offsetX = 0,
    this.offsetY = 0,
    this.showArrow = false,
    this.arrowRotation = 0,
    this.spotlightBuilder,
  });
}
