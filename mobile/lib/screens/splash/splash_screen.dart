import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../features/auth/auth_provider.dart';
import '../../features/auth/login_screen.dart';
import '../../features/chat/chat_list_screen.dart';
import 'widgets/bottom_wave.dart';
import 'widgets/chat_illustration.dart';
import 'widgets/chattrix_logo.dart';

/// Production-quality Splash Screen for Chattrix Mobile Application
/// - Recreates exact composition, typography, color palette, and illustrations from reference
/// - Light status bar with dark icons (SystemUiOverlayStyle.dark)
/// - Responsive scaling using LayoutBuilder & MediaQuery without overflow
/// - Beautiful entry animations & subtle ongoing loops
/// - Authentic auth navigation check
class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen>
    with TickerProviderStateMixin {
  // Main Entrance Animation Controller
  late AnimationController _entranceController;
  late Animation<double> _logoScale;
  late Animation<double> _logoOpacity;
  late Animation<Offset> _brandSlide;
  late Animation<double> _brandOpacity;
  late Animation<double> _taglineOpacity;
  late Animation<double> _illustrationScale;
  late Animation<double> _illustrationOpacity;

  // Continuous micro-floating loop controller
  late AnimationController _floatLoopController;

  // Loading bar looping controller
  late AnimationController _loadingController;

  Timer? _navTimer;

  @override
  void initState() {
    super.initState();

    // 1. Configure System UI Status Bar (Dark icons on transparent/light background)
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.light,
        systemNavigationBarColor: Colors.white,
        systemNavigationBarIconBrightness: Brightness.dark,
      ),
    );

    // 2. Entrance Animation (1400ms)
    _entranceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    );

    _logoScale = Tween<double>(begin: 0.82, end: 1.0).animate(
      CurvedAnimation(
        parent: _entranceController,
        curve: const Interval(0.0, 0.55, curve: Curves.easeOutBack),
      ),
    );

    _logoOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _entranceController,
        curve: const Interval(0.0, 0.40, curve: Curves.easeIn),
      ),
    );

    _brandSlide = Tween<Offset>(begin: const Offset(0, 0.25), end: Offset.zero).animate(
      CurvedAnimation(
        parent: _entranceController,
        curve: const Interval(0.20, 0.70, curve: Curves.easeOutCubic),
      ),
    );

    _brandOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _entranceController,
        curve: const Interval(0.20, 0.65, curve: Curves.easeIn),
      ),
    );

    _taglineOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _entranceController,
        curve: const Interval(0.40, 0.85, curve: Curves.easeIn),
      ),
    );

    _illustrationScale = Tween<double>(begin: 0.88, end: 1.0).animate(
      CurvedAnimation(
        parent: _entranceController,
        curve: const Interval(0.35, 0.90, curve: Curves.easeOutBack),
      ),
    );

    _illustrationOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _entranceController,
        curve: const Interval(0.30, 0.80, curve: Curves.easeIn),
      ),
    );

    _entranceController.forward();

    // 3. Floating Micro-Animations Controller (3.5s cycle)
    _floatLoopController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3500),
    )..repeat(reverse: true);

    // 4. Loading Bar Controller (1.4s cycle)
    _loadingController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat();

    // 5. Auth Navigation Check after minimum splash presentation time
    _scheduleNavigation();
  }

  void _scheduleNavigation() {
    _navTimer = Timer(const Duration(milliseconds: 2200), () async {
      if (!mounted) return;

      await ref.read(authProvider.notifier).checkAuth();
      if (!mounted) return;

      final auth = ref.read(authProvider);
      if (auth.isAuthenticated) {
        Navigator.of(context).pushReplacement(
          PageRouteBuilder(
            transitionDuration: const Duration(milliseconds: 500),
            pageBuilder: (context, animation, secondaryAnimation) => const ChatListScreen(),
            transitionsBuilder: (context, animation, secondaryAnimation, child) {
              return FadeTransition(opacity: animation, child: child);
            },
          ),
        );
      } else {
        Navigator.of(context).pushReplacement(
          PageRouteBuilder(
            transitionDuration: const Duration(milliseconds: 500),
            pageBuilder: (context, animation, secondaryAnimation) => const LoginScreen(),
            transitionsBuilder: (context, animation, secondaryAnimation, child) {
              return FadeTransition(opacity: animation, child: child);
            },
          ),
        );
      }
    });
  }

  @override
  void dispose() {
    _navTimer?.cancel();
    _entranceController.dispose();
    _floatLoopController.dispose();
    _loadingController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          // Background Gradient base
          Positioned.fill(
            child: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.white,
                    Color(0xFFFAFAFE),
                    Color(0xFFF7F4FF),
                  ],
                  stops: [0.0, 0.5, 1.0],
                ),
              ),
            ),
          ),

          // Layer 10: Smooth Decorative Lavender Waves at Bottom
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            height: MediaQuery.of(context).size.height * 0.22,
            child: AnimatedBuilder(
              animation: _floatLoopController,
              builder: (context, _) {
                return BottomLavenderWaves(
                  animationOffset: _floatLoopController.value,
                );
              },
            ),
          ),

          // Main Screen Content respecting SafeArea
          SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final screenHeight = constraints.maxHeight;

                // Dynamically balance vertical spacings based on available height
                final topSpacing = screenHeight > 700 ? 28.0 : 12.0;
                final logoToBrandSpacing = screenHeight > 700 ? 14.0 : 8.0;
                final brandToTaglineSpacing = screenHeight > 700 ? 8.0 : 4.0;
                final taglineStatementSpacing = screenHeight > 700 ? 18.0 : 10.0;
                final statementToIllustrationSpacing = screenHeight > 700 ? 16.0 : 8.0;
                final illustrationToLoadingSpacing = screenHeight > 700 ? 26.0 : 14.0;

                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24.0),
                  child: Column(
                    children: [
                      SizedBox(height: topSpacing),

                      // 2. Chattrix Brand Logo
                      AnimatedBuilder(
                        animation: _entranceController,
                        builder: (context, child) {
                          return Opacity(
                            opacity: _logoOpacity.value,
                            child: Transform.scale(
                              scale: _logoScale.value,
                              child: child,
                            ),
                          );
                        },
                        child: const ChattrixLogo(size: 82),
                      ),

                      SizedBox(height: logoToBrandSpacing),

                      // 3. Brand Name: "Chatt" (Dark) + "rix" (Purple)
                      SlideTransition(
                        position: _brandSlide,
                        child: FadeTransition(
                          opacity: _brandOpacity,
                          child: RichText(
                            text: TextSpan(
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 34,
                                fontWeight: FontWeight.w800,
                                letterSpacing: -0.8,
                              ),
                              children: const [
                                TextSpan(
                                  text: 'Chatt',
                                  style: TextStyle(
                                    color: Color(0xFF111827),
                                  ),
                                ),
                                TextSpan(
                                  text: 'rix',
                                  style: TextStyle(
                                    color: Color(0xFF6C4DF6),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),

                      SizedBox(height: brandToTaglineSpacing),

                      // 4. Tagline: "Connect. Chat. Stay Close."
                      FadeTransition(
                        opacity: _taglineOpacity,
                        child: Text(
                          'Connect. Chat. Stay Close.',
                          textAlign: TextAlign.center,
                          style: GoogleFonts.inter(
                            fontSize: 14.5,
                            fontWeight: FontWeight.w500,
                            letterSpacing: 0.3,
                            color: const Color(0xFF667085),
                          ),
                        ),
                      ),

                      SizedBox(height: taglineStatementSpacing),

                      // 5. Brand Message: "More than Messages / It's People"
                      FadeTransition(
                        opacity: _taglineOpacity,
                        child: Column(
                          children: [
                            Text(
                              'More than Messages',
                              textAlign: TextAlign.center,
                              style: GoogleFonts.caveat(
                                fontSize: 24,
                                fontWeight: FontWeight.w600,
                                color: const Color(0xFF8B5CF6).withValues(alpha: 0.85),
                                height: 1.1,
                              ),
                            ),
                            Text(
                              "It's People",
                              textAlign: TextAlign.center,
                              style: GoogleFonts.caveat(
                                fontSize: 24,
                                fontWeight: FontWeight.w600,
                                color: const Color(0xFF8B5CF6).withValues(alpha: 0.85),
                                height: 1.1,
                              ),
                            ),
                          ],
                        ),
                      ),

                      SizedBox(height: statementToIllustrationSpacing),

                      // 6. Main 3D Chat Illustration (Responsive Flexible container)
                      Expanded(
                        child: AnimatedBuilder(
                          animation: _entranceController,
                          builder: (context, child) {
                            return Opacity(
                              opacity: _illustrationOpacity.value,
                              child: Transform.scale(
                                scale: _illustrationScale.value,
                                child: child,
                              ),
                            );
                          },
                          child: AnimatedBuilder(
                            animation: _floatLoopController,
                            builder: (context, child) {
                              return MainChatIllustration(
                                floatAnimationValue: _floatLoopController.value,
                              );
                            },
                          ),
                        ),
                      ),

                      SizedBox(height: illustrationToLoadingSpacing),

                      // 8. Horizontal Loading Indicator (Track & Looping Purple Pill)
                      _buildLoadingIndicator(),

                      const SizedBox(height: 10),

                      // 9. Loading Text: "Building a more connected world"
                      Text(
                        'Building a more connected world',
                        textAlign: TextAlign.center,
                        style: GoogleFonts.inter(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w500,
                          letterSpacing: 0.2,
                          color: const Color(0xFF71717A),
                        ),
                      ),

                      const SizedBox(height: 36),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  /// Custom animated horizontal loading bar indicator:
  /// Track: Light lavender
  /// Progress: Purple smooth looping bar
  Widget _buildLoadingIndicator() {
    return Container(
      width: 58,
      height: 4.5,
      decoration: BoxDecoration(
        color: const Color(0xFFEDE7FF),
        borderRadius: BorderRadius.circular(3),
      ),
      clipBehavior: Clip.antiAlias,
      child: AnimatedBuilder(
        animation: _loadingController,
        builder: (context, child) {
          final progress = _loadingController.value;
          // Smooth sweeping pill
          final pillWidth = 26.0;
          final availableWidth = 58.0;
          final left = (progress * (availableWidth + pillWidth)) - pillWidth;

          return Stack(
            children: [
              Positioned(
                left: left,
                top: 0,
                bottom: 0,
                width: pillWidth,
                child: Container(
                  decoration: BoxDecoration(
                    color: const Color(0xFF6C4DF6),
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
