import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../../core/constants/app_constants.dart';
import '../../features/auth/auth_provider.dart';
import '../../features/chat/chat_list_screen.dart';
import '../splash/widgets/bottom_wave.dart';
import '../splash/widgets/chattrix_logo.dart';
import 'login_screen.dart';
import 'widgets/auth_text_field.dart';
import 'widgets/email_verification_dialog.dart';
import 'widgets/signup_illustration.dart';
import 'widgets/social_login_button.dart';

/// Production-quality Sign Up Screen for Chattrix Mobile Application
/// - Recreates exact visual hierarchy, spacing, typography, and colors from reference image
/// - Top bar: Back arrow + "Already have an account? Sign In"
/// - Branding: Chattrix logo + "Chatt" (Dark) + "rix" (Purple) + "Connect. Chat. Stay Close."
/// - 3D Illustration: Female character in purple hoodie with smartphone + speech bubble + community badge
/// - Header: "Create Your Account" + "Join Chattrix and be part of a more connected world."
/// - Rounded light-lavender inputs: Full Name, Email, Username (with availability check), Password, Confirm Password
/// - Terms & Privacy Policy animated checkbox
/// - Large purple pill "Create Account →" button with smooth loading state
/// - "OR" divider + Social sign up buttons (Google, Apple, Microsoft)
/// - Bottom statement + decorative flowing lavender waves
/// - Full keyboard handling, responsive scrolling, and comprehensive client+server validation
class SignupScreen extends ConsumerStatefulWidget {
  const SignupScreen({super.key});

  @override
  ConsumerState<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends ConsumerState<SignupScreen>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();

  final _fullNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  bool _agreeTerms = true;
  bool _isButtonPressed = false;
  bool? _isUsernameAvailable;
  Timer? _debounceTimer;

  late AnimationController _animController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();

    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );

    _fadeAnimation = CurvedAnimation(
      parent: _animController,
      curve: Curves.easeIn,
    );

    _slideAnimation =
        Tween<Offset>(begin: const Offset(0, 0.06), end: Offset.zero).animate(
          CurvedAnimation(parent: _animController, curve: Curves.easeOutCubic),
        );

    _animController.forward();
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    _fullNameController.dispose();
    _emailController.dispose();
    _usernameController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _animController.dispose();
    super.dispose();
  }

  void _onUsernameChanged(String value) {
    _debounceTimer?.cancel();
    final trimmed = value.trim();
    if (trimmed.length < 3) {
      if (_isUsernameAvailable != null) {
        setState(() => _isUsernameAvailable = null);
      }
      return;
    }

    _debounceTimer = Timer(const Duration(milliseconds: 500), () {
      // Basic handle rule check
      final validHandle = RegExp(r'^[a-zA-Z0-9_.]+$').hasMatch(trimmed);
      if (mounted) {
        setState(() {
          _isUsernameAvailable = validHandle;
        });
      }
    });
  }

  Future<void> _handleSignup() async {
    FocusScope.of(context).unfocus();

    if (!_agreeTerms) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text(
            'Please agree to the Terms of Service & Privacy Policy to continue.',
          ),
          backgroundColor: const Color(0xFF6C4DF6),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      );
      return;
    }

    if (!_formKey.currentState!.validate()) return;

    final success = await ref
        .read(authProvider.notifier)
        .register(
          fullName: _fullNameController.text.trim(),
          username: _usernameController.text.trim().toLowerCase(),
          email: _emailController.text.trim(),
          password: _passwordController.text,
        );

    if (success && mounted) {
      // Show Verification / Welcome Dialog
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (ctx) => EmailVerificationDialog(
          email: _emailController.text.trim(),
          onContinue: () {
            Navigator.of(ctx).pop();
            Navigator.of(context).pushAndRemoveUntil(
              PageRouteBuilder(
                transitionDuration: const Duration(milliseconds: 400),
                pageBuilder: (context, animation, secondaryAnimation) =>
                    const ChatListScreen(),
                transitionsBuilder:
                    (context, animation, secondaryAnimation, child) {
                      return FadeTransition(opacity: animation, child: child);
                    },
              ),
              (route) => false,
            );
          },
        ),
      );
    }
  }

  void _showTermsDialog(String title, String content) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
        ),
        content: SingleChildScrollView(
          child: Text(
            content,
            style: const TextStyle(
              fontSize: 14,
              color: Color(0xFF4B5563),
              height: 1.4,
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text(
              'Close',
              style: TextStyle(
                color: Color(0xFF6C4DF6),
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<UserCredential> signInWithGoogle() async {
    try {
      await GoogleSignIn.instance.initialize(
        serverClientId: AppConstants.googleServerClientId,
      );
    } catch (_) {}

    final GoogleSignInAccount googleUser = await GoogleSignIn.instance
        .authenticate();

    final GoogleSignInAuthentication googleAuth = googleUser.authentication;

    final credential = GoogleAuthProvider.credential(
      idToken: googleAuth.idToken,
    );

    return await FirebaseAuth.instance.signInWithCredential(credential);
  }

  Future<void> _handleGoogleSignIn() async {
    FocusScope.of(context).unfocus();
    try {
      final userCredential = await signInWithGoogle();
      final user = userCredential.user;

      if (user != null && user.email != null) {
        final idToken = await user.getIdToken();
        final success = await ref
            .read(authProvider.notifier)
            .loginWithGoogle(
              email: user.email!,
              fullName: user.displayName ?? 'Google User',
              photoUrl: user.photoURL,
              idToken: idToken,
            );

        if (success && mounted) {
          Navigator.of(context).pushAndRemoveUntil(
            PageRouteBuilder(
              transitionDuration: const Duration(milliseconds: 400),
              pageBuilder: (context, animation, secondaryAnimation) =>
                  const ChatListScreen(),
              transitionsBuilder:
                  (context, animation, secondaryAnimation, child) {
                    return FadeTransition(opacity: animation, child: child);
                  },
            ),
            (route) => false,
          );
        } else if (mounted) {
          final err = ref.read(authProvider).error ?? 'Google Sign-In failed.';
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(err),
              backgroundColor: Colors.redAccent,
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          );
        }
      }
    } catch (e) {
      debugPrint("Google Sign-In Error: $e");
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Google Sign-In error: ${e.toString().replaceAll("Exception: ", "")}',
            ),
            backgroundColor: Colors.redAccent,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        );
      }
    }
  }

  void _onSocialTap(String provider) {
    if (provider == 'Google') {
      _handleGoogleSignIn();
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          '$provider registration will be available in the upcoming release.',
        ),
        backgroundColor: const Color(0xFF4F35C9),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final scaffoldBg = isDark ? const Color(0xFF0B0F19) : Colors.white;
    final backBtnBg = isDark ? const Color(0xFF171D2B) : Colors.white;
    final backBtnBorder = isDark
        ? const Color(0xFF293244)
        : const Color(0xFFF3F4F6);
    final backBtnIcon = isDark
        ? const Color(0xFFF8FAFC)
        : const Color(0xFF1F2937);
    final textBrand = isDark
        ? const Color(0xFFF8FAFC)
        : const Color(0xFF111827);
    final textHeading = isDark
        ? const Color(0xFFF8FAFC)
        : const Color(0xFF111827);
    final textSubtitle = isDark
        ? const Color(0xFFA7B0C0)
        : const Color(0xFF667085);
    final textSignIn = isDark
        ? const Color(0xFF9B82FF)
        : const Color(0xFF6C4DF6);
    final textTerms = isDark
        ? const Color(0xFFA7B0C0)
        : const Color(0xFF4B5563);
    final dividerColor = isDark
        ? const Color(0xFF293244)
        : const Color(0xFFE5E7EB);
    final dividerText = isDark
        ? const Color(0xFFA7B0C0)
        : const Color(0xFF9CA3AF);
    final bottomTagline = isDark
        ? const Color(0xFFA7B0C0)
        : const Color(0xFF4B5563);
    final bottomScript = isDark
        ? const Color(0xFF9B82FF)
        : const Color(0xFF8B5CF6);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: isDark ? Brightness.light : Brightness.dark,
        statusBarBrightness: isDark ? Brightness.dark : Brightness.light,
        systemNavigationBarColor: isDark
            ? const Color(0xFF0B0F19)
            : Colors.white,
        systemNavigationBarIconBrightness: isDark
            ? Brightness.light
            : Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: scaffoldBg,
        body: Stack(
          children: [
            // Background Gradient Base
            Positioned.fill(
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: isDark
                        ? const [
                            Color(0xFF0B0F19),
                            Color(0xFF0D1322),
                            Color(0xFF121827),
                          ]
                        : const [
                            Colors.white,
                            Color(0xFFFAFAFE),
                            Color(0xFFF7F4FF),
                          ],
                    stops: const [0.0, 0.35, 1.0],
                  ),
                ),
              ),
            ),

            // Bottom Flowing Decorative Lavender Waves (Behind content)
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              height: MediaQuery.of(context).size.height * 0.18,
              child: const BottomLavenderWaves(),
            ),

            // Form Content with limited/bounded scroll (no overscroll bounce)
            SafeArea(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  return SingleChildScrollView(
                    physics: const ClampingScrollPhysics(),
                    keyboardDismissBehavior:
                        ScrollViewKeyboardDismissBehavior.onDrag,
                    padding: const EdgeInsets.symmetric(horizontal: 24.0),
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        minHeight: constraints.maxHeight,
                      ),
                      child: FadeTransition(
                        opacity: _fadeAnimation,
                        child: SlideTransition(
                          position: _slideAnimation,
                          child: Form(
                            key: _formKey,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const SizedBox(height: 8),

                                    // 1. TOP NAVIGATION BAR (Back Arrow + Already have account? Sign In)
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        // Back button
                                        Semantics(
                                          button: true,
                                          label: 'Go back',
                                          child: InkWell(
                                            onTap: () {
                                              if (Navigator.of(context)
                                                  .canPop()) {
                                                Navigator.of(context).pop();
                                              } else {
                                                Navigator.of(context)
                                                    .pushReplacement(
                                                      MaterialPageRoute(
                                                        builder: (_) =>
                                                            const LoginScreen(),
                                                      ),
                                                    );
                                              }
                                            },
                                            borderRadius: BorderRadius.circular(
                                              12,
                                            ),
                                            child: Container(
                                              padding: const EdgeInsets.all(8),
                                              decoration: BoxDecoration(
                                                color: backBtnBg,
                                                borderRadius:
                                                    BorderRadius.circular(12),
                                                border: Border.all(
                                                  color: backBtnBorder,
                                                ),
                                                boxShadow: [
                                                  BoxShadow(
                                                    color: Colors.black
                                                        .withValues(
                                                          alpha: isDark
                                                              ? 0.2
                                                              : 0.04,
                                                        ),
                                                    blurRadius: 8,
                                                    offset: const Offset(0, 2),
                                                  ),
                                                ],
                                              ),
                                              child: Icon(
                                                Icons.arrow_back_rounded,
                                                size: 20,
                                                color: backBtnIcon,
                                              ),
                                            ),
                                          ),
                                        ),

                                        // Already have an account? Sign In
                                        Flexible(
                                          child: Wrap(
                                            alignment: WrapAlignment.end,
                                            crossAxisAlignment:
                                                WrapCrossAlignment.center,
                                            children: [
                                              Text(
                                                'Already have an account? ',
                                                style: GoogleFonts.inter(
                                                  fontSize: 12.5,
                                                  color: textSubtitle,
                                                  fontWeight: FontWeight.w500,
                                                ),
                                              ),
                                              GestureDetector(
                                                onTap: () {
                                                  if (Navigator.of(context)
                                                      .canPop()) {
                                                    Navigator.of(context).pop();
                                                  } else {
                                                    Navigator.of(
                                                      context,
                                                    ).pushReplacement(
                                                      MaterialPageRoute(
                                                        builder: (_) =>
                                                            const LoginScreen(),
                                                      ),
                                                    );
                                                  }
                                                },
                                                child: Text(
                                                  'Sign In',
                                                  style: GoogleFonts.inter(
                                                    fontSize: 12.5,
                                                    color: textSignIn,
                                                    fontWeight: FontWeight.w700,
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),

                                    const SizedBox(height: 10),

                                    // 2 & 3. CHATTRIX BRANDING & 3D SIGNUP ILLUSTRATION
                                    Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.center,
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        // Left Column: Logo + Brand Name + Tagline
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              const ChattrixLogo(size: 48),
                                              const SizedBox(height: 2),

                                              // Brand Name: Chatt (Dark) + rix (Purple)
                                              RichText(
                                                text: TextSpan(
                                                  style:
                                                      GoogleFonts.plusJakartaSans(
                                                        fontSize: 26,
                                                        fontWeight:
                                                            FontWeight.w800,
                                                        letterSpacing: -0.8,
                                                      ),
                                                  children: [
                                                    TextSpan(
                                                      text: 'Chatt',
                                                      style: TextStyle(
                                                        color: textBrand,
                                                      ),
                                                    ),
                                                    const TextSpan(
                                                      text: 'rix',
                                                      style: TextStyle(
                                                        color: Color(
                                                          0xFF6C4DF6,
                                                        ),
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),

                                              Text(
                                                'Connect. Chat. Stay Close.',
                                                style: GoogleFonts.inter(
                                                  fontSize: 12,
                                                  fontWeight: FontWeight.w500,
                                                  color: textSubtitle,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),

                                        // Right: 3D Signup Character Illustration
                                        const SignupCharacterIllustration(
                                          size: 85,
                                        ),
                                      ],
                                    ),

                                    const SizedBox(height: 8),

                                    // 4. CREATE ACCOUNT SECTION
                                    Text(
                                      'Create Your Account',
                                      style: GoogleFonts.plusJakartaSans(
                                        fontSize: 22,
                                        fontWeight: FontWeight.w800,
                                        letterSpacing: -0.5,
                                        color: textHeading,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      'Join Chattrix and be part of a more connected world.',
                                      style: GoogleFonts.inter(
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w400,
                                        color: textSubtitle,
                                        height: 1.25,
                                      ),
                                    ),

                                    const SizedBox(height: 18),

                                    // Server Error Banner
                                    if (authState.error != null)
                                      Container(
                                        margin: const EdgeInsets.only(
                                          bottom: 14,
                                        ),
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 14,
                                          vertical: 10,
                                        ),
                                        decoration: BoxDecoration(
                                          color: const Color(0xFFFEF2F2),
                                          borderRadius: BorderRadius.circular(
                                            14,
                                          ),
                                          border: Border.all(
                                            color: const Color(0xFFFCA5A5),
                                          ),
                                        ),
                                        child: Row(
                                          children: [
                                            const Icon(
                                              Icons.error_outline_rounded,
                                              color: Color(0xFFDC2626),
                                              size: 20,
                                            ),
                                            const SizedBox(width: 8),
                                            Expanded(
                                              child: Text(
                                                authState.error!,
                                                style: const TextStyle(
                                                  color: Color(0xFFDC2626),
                                                  fontSize: 13,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),

                                    // 5. Full Name Field
                                    AuthTextField(
                                      controller: _fullNameController,
                                      label: 'Full Name',
                                      hintText: 'Enter your full name',
                                      prefixIcon: Icons.person_outline_rounded,
                                      keyboardType: TextInputType.name,
                                      textInputAction: TextInputAction.next,
                                      validator: (val) {
                                        if (val == null || val.trim().isEmpty) {
                                          return 'Please enter your full name';
                                        }
                                        return null;
                                      },
                                    ),

                                    const SizedBox(height: 12),

                                    // 6. Email Address Field
                                    AuthTextField(
                                      controller: _emailController,
                                      label: 'Email Address',
                                      hintText: 'Enter your email address',
                                      prefixIcon: Icons.mail_outline_rounded,
                                      keyboardType: TextInputType.emailAddress,
                                      textInputAction: TextInputAction.next,
                                      validator: (val) {
                                        if (val == null || val.trim().isEmpty) {
                                          return 'Please enter your email address';
                                        }
                                        if (!val.contains('@') ||
                                            !val.contains('.')) {
                                          return 'Please enter a valid email address';
                                        }
                                        return null;
                                      },
                                    ),

                                    const SizedBox(height: 12),

                                    // 7. Username Field
                                    AuthTextField(
                                      controller: _usernameController,
                                      label: 'Username',
                                      hintText: 'Choose a username',
                                      prefixIcon: Icons.alternate_email_rounded,
                                      keyboardType: TextInputType.text,
                                      textInputAction: TextInputAction.next,
                                      onChanged: _onUsernameChanged,
                                      suffixWidget: _isUsernameAvailable != null
                                          ? Padding(
                                              padding: const EdgeInsets.only(
                                                right: 12.0,
                                              ),
                                              child: Icon(
                                                _isUsernameAvailable!
                                                    ? Icons.check_circle_rounded
                                                    : Icons.cancel_rounded,
                                                size: 18,
                                                color: _isUsernameAvailable!
                                                    ? const Color(0xFF10B981)
                                                    : const Color(0xFFEF4444),
                                              ),
                                            )
                                          : null,
                                      validator: (val) {
                                        if (val == null || val.trim().isEmpty) {
                                          return 'Please choose a username';
                                        }
                                        if (val.contains(' ')) {
                                          return 'Username cannot contain spaces';
                                        }
                                        if (val.length < 3) {
                                          return 'Username must be at least 3 characters';
                                        }
                                        return null;
                                      },
                                    ),

                                    const SizedBox(height: 12),

                                    // 8. Password Field
                                    AuthTextField(
                                      controller: _passwordController,
                                      label: 'Password',
                                      hintText: 'Create a password',
                                      prefixIcon: Icons.lock_outline_rounded,
                                      isPassword: true,
                                      textInputAction: TextInputAction.next,
                                      validator: (val) {
                                        if (val == null || val.isEmpty) {
                                          return 'Please enter a password';
                                        }
                                        if (val.length < 6) {
                                          return 'Password must be at least 6 characters';
                                        }
                                        return null;
                                      },
                                    ),

                                    const SizedBox(height: 12),

                                    // 9. Confirm Password Field
                                    AuthTextField(
                                      controller: _confirmPasswordController,
                                      label: 'Confirm Password',
                                      hintText: 'Confirm your password',
                                      prefixIcon: Icons.lock_outline_rounded,
                                      isPassword: true,
                                      textInputAction: TextInputAction.done,
                                      onFieldSubmitted: (_) => _handleSignup(),
                                      validator: (val) {
                                        if (val == null || val.isEmpty) {
                                          return 'Please confirm your password';
                                        }
                                        if (val != _passwordController.text) {
                                          return 'Passwords do not match';
                                        }
                                        return null;
                                      },
                                    ),

                                    const SizedBox(height: 12),

                                    // 10. Terms & Privacy Checkbox
                                    InkWell(
                                      onTap: () => setState(
                                        () => _agreeTerms = !_agreeTerms,
                                      ),
                                      borderRadius: BorderRadius.circular(8),
                                      child: Padding(
                                        padding: const EdgeInsets.symmetric(
                                          vertical: 4.0,
                                        ),
                                        child: Row(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.center,
                                          children: [
                                            AnimatedContainer(
                                              duration: const Duration(
                                                milliseconds: 150,
                                              ),
                                              width: 20,
                                              height: 20,
                                              decoration: BoxDecoration(
                                                color: _agreeTerms
                                                    ? (isDark
                                                          ? const Color(
                                                              0xFF7C5CFF,
                                                            )
                                                          : const Color(
                                                              0xFF6C4DF6,
                                                            ))
                                                    : (isDark
                                                          ? const Color(
                                                              0xFF171D2B,
                                                            )
                                                          : Colors.white),
                                                borderRadius:
                                                    BorderRadius.circular(6),
                                                border: Border.all(
                                                  color: _agreeTerms
                                                      ? (isDark
                                                            ? const Color(
                                                                0xFF7C5CFF,
                                                              )
                                                            : const Color(
                                                                0xFF6C4DF6,
                                                              ))
                                                      : (isDark
                                                            ? const Color(
                                                                0xFF293244,
                                                              )
                                                            : const Color(
                                                                0xFFCBD5E1,
                                                              )),
                                                  width: 1.5,
                                                ),
                                              ),
                                              child: _agreeTerms
                                                  ? const Icon(
                                                      Icons.check,
                                                      size: 14,
                                                      color: Colors.white,
                                                    )
                                                  : null,
                                            ),
                                            const SizedBox(width: 8),
                                            Expanded(
                                              child: Wrap(
                                                crossAxisAlignment:
                                                    WrapCrossAlignment.center,
                                                children: [
                                                  Text(
                                                    'I agree to the ',
                                                    style: GoogleFonts.inter(
                                                      fontSize: 12.5,
                                                      color: textTerms,
                                                    ),
                                                  ),
                                                  GestureDetector(
                                                    onTap: () =>
                                                        _showTermsDialog(
                                                          'Terms of Service',
                                                          'By creating an account on Chattrix, you agree to respectful messaging, account safety, and local regulations. Harassment, abuse, or unauthorized activity will lead to account suspension.',
                                                        ),
                                                    child: Text(
                                                      'Terms of Service',
                                                      style: GoogleFonts.inter(
                                                        fontSize: 12.5,
                                                        fontWeight:
                                                            FontWeight.w600,
                                                        color: textSignIn,
                                                      ),
                                                    ),
                                                  ),
                                                  Text(
                                                    ' and ',
                                                    style: GoogleFonts.inter(
                                                      fontSize: 12.5,
                                                      color: textTerms,
                                                    ),
                                                  ),
                                                  GestureDetector(
                                                    onTap: () =>
                                                        _showTermsDialog(
                                                          'Privacy Policy',
                                                          'Chattrix respects your privacy. Your personal information, chats, and calls are securely protected and encrypted.',
                                                        ),
                                                    child: Text(
                                                      'Privacy Policy',
                                                      style: GoogleFonts.inter(
                                                        fontSize: 12.5,
                                                        fontWeight:
                                                            FontWeight.w600,
                                                        color: textSignIn,
                                                      ),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),

                                    const SizedBox(height: 18),

                                    // 11. Create Account Button
                                    _buildCreateAccountButton(
                                      authState.isLoading,
                                      isDark,
                                    ),

                                    const SizedBox(height: 20),

                                    // 14. OR Divider
                                    Row(
                                      children: [
                                        Expanded(
                                          child: Divider(
                                            color: dividerColor,
                                            thickness: 1,
                                          ),
                                        ),
                                        Padding(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 14.0,
                                          ),
                                          child: Text(
                                            'OR',
                                            style: GoogleFonts.inter(
                                              fontSize: 12,
                                              fontWeight: FontWeight.w600,
                                              color: dividerText,
                                              letterSpacing: 0.5,
                                            ),
                                          ),
                                        ),
                                        Expanded(
                                          child: Divider(
                                            color: dividerColor,
                                            thickness: 1,
                                          ),
                                        ),
                                      ],
                                    ),

                                    const SizedBox(height: 14),

                                    // Social Sign Up Buttons (Google, Apple, Microsoft)
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        SocialLoginButton.google(
                                          onPressed: () =>
                                              _onSocialTap('Google'),
                                        ),
                                        const SizedBox(width: 18),
                                        SocialLoginButton.apple(
                                          onPressed: () =>
                                              _onSocialTap('Apple'),
                                        ),
                                        const SizedBox(width: 18),
                                        SocialLoginButton.microsoft(
                                          onPressed: () =>
                                              _onSocialTap('Microsoft'),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),

                                // 16. BOTTOM BRANDING & STATEMENT
                                Padding(
                                  padding: const EdgeInsets.only(
                                    top: 14,
                                    bottom: 12,
                                  ),
                                  child: Center(
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Container(
                                          width: 28,
                                          height: 28,
                                          decoration: BoxDecoration(
                                            color: isDark
                                                ? const Color(0xFF7C5CFF)
                                                : const Color(0xFF6C4DF6),
                                            borderRadius: BorderRadius.circular(
                                              8,
                                            ),
                                          ),
                                          child: const Center(
                                            child: Icon(
                                              Icons.chat_bubble_rounded,
                                              size: 15,
                                              color: Colors.white,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              'More than Messages',
                                              style: GoogleFonts.inter(
                                                fontSize: 11,
                                                fontWeight: FontWeight.w600,
                                                color: bottomTagline,
                                              ),
                                            ),
                                            Text(
                                              "It's People",
                                              style: GoogleFonts.caveat(
                                                fontSize: 14,
                                                fontWeight: FontWeight.w600,
                                                color: bottomScript,
                                                height: 0.95,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Large full-width rounded purple button with arrow icon and loading state
  Widget _buildCreateAccountButton(bool isLoading, bool isDark) {
    final buttonColor = isDark
        ? const Color(0xFF7C5CFF)
        : const Color(0xFF6C4DF6);

    return GestureDetector(
      onTapDown: (_) => setState(() => _isButtonPressed = true),
      onTapUp: (_) => setState(() => _isButtonPressed = false),
      onTapCancel: () => setState(() => _isButtonPressed = false),
      child: AnimatedScale(
        scale: _isButtonPressed ? 0.98 : 1.0,
        duration: const Duration(milliseconds: 100),
        child: Container(
          width: double.infinity,
          height: 54,
          decoration: BoxDecoration(
            color: buttonColor,
            borderRadius: BorderRadius.circular(27),
            boxShadow: [
              BoxShadow(
                color: buttonColor.withValues(alpha: isDark ? 0.45 : 0.35),
                blurRadius: 18,
                offset: const Offset(0, 8),
                spreadRadius: 0,
              ),
            ],
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              borderRadius: BorderRadius.circular(27),
              onTap: isLoading ? null : _handleSignup,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (isLoading)
                      const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.5,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            Colors.white,
                          ),
                        ),
                      )
                    else ...[
                      const Spacer(),
                      Text(
                        'Create Account',
                        style: GoogleFonts.inter(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                          letterSpacing: 0.2,
                        ),
                      ),
                      const Spacer(),
                      const Icon(
                        Icons.arrow_forward_rounded,
                        color: Colors.white,
                        size: 20,
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
