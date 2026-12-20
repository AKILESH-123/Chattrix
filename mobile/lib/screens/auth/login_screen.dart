import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../../core/constants/app_constants.dart';
import '../../core/services/api_service.dart';
import '../../features/auth/auth_provider.dart';
import '../../features/auth/signup_screen.dart';
import '../../features/chat/chat_list_screen.dart';
import '../splash/widgets/bottom_wave.dart';
import '../splash/widgets/chattrix_logo.dart';
import 'widgets/login_illustration.dart';
import 'widgets/login_text_field.dart';
import 'widgets/social_login_button.dart';

/// Production-quality Login Screen for Chattrix Mobile Application
/// - Recreates exact composition, visual hierarchy, spacing and colors of reference image
/// - Light mode design with Chattrix Purple (#6C4DF6) identity
/// - Top branding + 3D illustration
/// - Welcome Back section
/// - Rounded light-lavender Email and Password fields
/// - Remember Me checkbox & Forgot Password
/// - Sign In button with right arrow, smooth feedback, loading indicator
/// - OR divider + Social login buttons (Google, Apple, Microsoft)
/// - "Don't have an account? Sign Up"
/// - Flowing decorative lavender waves at bottom + "More than Messages It's People" statement
/// - Responsive and keyboard-safe via SingleChildScrollView and LayoutBuilder
class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _rememberMe = true;
  bool _isButtonPressed = false;

  late AnimationController _animController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  static const String _prefRememberMe = 'chattrix_remember_me';
  static const String _prefSavedEmail = 'chattrix_saved_email';

  @override
  void initState() {
    super.initState();

    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );

    _fadeAnimation = CurvedAnimation(
      parent: _animController,
      curve: Curves.easeIn,
    );

    _slideAnimation =
        Tween<Offset>(begin: const Offset(0, 0.08), end: Offset.zero).animate(
          CurvedAnimation(parent: _animController, curve: Curves.easeOutCubic),
        );

    _animController.forward();
    _loadRememberMe();
  }

  Future<void> _loadRememberMe() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final remember = prefs.getBool(_prefRememberMe) ?? true;
      final savedEmail = prefs.getString(_prefSavedEmail) ?? '';
      if (mounted) {
        setState(() {
          _rememberMe = remember;
          if (remember && savedEmail.isNotEmpty) {
            _emailController.text = savedEmail;
          }
        });
      }
    } catch (_) {}
  }

  Future<void> _saveRememberMe() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_prefRememberMe, _rememberMe);
      if (_rememberMe) {
        await prefs.setString(_prefSavedEmail, _emailController.text.trim());
      } else {
        await prefs.remove(_prefSavedEmail);
      }
    } catch (_) {}
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _animController.dispose();
    super.dispose();
  }

  Future<void> _handleSignIn() async {
    // Dismiss soft keyboard
    FocusScope.of(context).unfocus();

    if (!_formKey.currentState!.validate()) return;

    await _saveRememberMe();

    final success = await ref
        .read(authProvider.notifier)
        .login(_emailController.text.trim(), _passwordController.text);

    if (success && mounted) {
      Navigator.of(context).pushReplacement(
        PageRouteBuilder(
          transitionDuration: const Duration(milliseconds: 400),
          pageBuilder: (context, animation, secondaryAnimation) =>
              const ChatListScreen(),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            return FadeTransition(opacity: animation, child: child);
          },
        ),
      );
    }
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
          Navigator.of(context).pushReplacement(
            PageRouteBuilder(
              transitionDuration: const Duration(milliseconds: 400),
              pageBuilder: (context, animation, secondaryAnimation) =>
                  const ChatListScreen(),
              transitionsBuilder:
                  (context, animation, secondaryAnimation, child) {
                    return FadeTransition(opacity: animation, child: child);
                  },
            ),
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
          '$provider login will be available in the upcoming release.',
        ),
        backgroundColor: const Color(0xFF4F35C9),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _onForgotPassword() {
    final emailCtrl = TextEditingController(text: _emailController.text.trim());
    bool isSubmitting = false;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          title: Row(
            children: const [
              Icon(
                Icons.lock_reset_rounded,
                color: Color(0xFF6C4DF6),
                size: 28,
              ),
              SizedBox(width: 10),
              Text(
                'Reset Password',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Enter your registered email address to receive password reset instructions.',
                style: TextStyle(fontSize: 13, color: Color(0xFF4B5563)),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: emailCtrl,
                keyboardType: TextInputType.emailAddress,
                decoration: InputDecoration(
                  labelText: 'Email Address',
                  prefixIcon: const Icon(
                    Icons.email_outlined,
                    color: Color(0xFF6C4DF6),
                  ),
                  filled: true,
                  fillColor: const Color(0xFFF8FAFC),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text(
                'Cancel',
                style: TextStyle(color: Color(0xFF64748B)),
              ),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF6C4DF6),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onPressed: isSubmitting
                  ? null
                  : () async {
                      final email = emailCtrl.text.trim();
                      if (email.isEmpty) return;
                      setDialogState(() => isSubmitting = true);
                      try {
                        final res = await ApiService().forgotPassword(email);
                        if (mounted) {
                          Navigator.of(ctx).pop();
                          final msg =
                              res.data?['message'] ??
                              'Password reset request submitted.';
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(msg),
                              backgroundColor: const Color(0xFF10B981),
                            ),
                          );
                        }
                      } catch (e) {
                        if (mounted) {
                          Navigator.of(ctx).pop();
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('Request failed: $e'),
                              backgroundColor: const Color(0xFFEF4444),
                            ),
                          );
                        }
                      }
                    },
              child: isSubmitting
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Text('Send Reset Link'),
            ),
          ],
        ),
      ),
    );
  }

  void _showServerSettingsDialog() {
    final controller = TextEditingController(text: AppConstants.serverHost);
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: const [
            Icon(Icons.dns_rounded, color: Color(0xFF6C4DF6)),
            SizedBox(width: 8),
            Text(
              'Server IP / Host',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Specify the backend server host address:',
              style: TextStyle(fontSize: 13, color: Color(0xFF6B7280)),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: controller,
              decoration: InputDecoration(
                hintText: '127.0.0.1 or 10.50.244.189',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                isDense: true,
              ),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              children: [
                ActionChip(
                  label: const Text('127.0.0.1 (USB)'),
                  onPressed: () => controller.text = '127.0.0.1',
                ),
                ActionChip(
                  label: const Text('Wi-Fi LAN IP'),
                  onPressed: () => controller.text = '10.50.244.189',
                ),
                ActionChip(
                  label: const Text('10.0.2.2 (Emulator)'),
                  onPressed: () => controller.text = '10.0.2.2',
                ),
              ],
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text(
              'Cancel',
              style: TextStyle(color: Color(0xFF6B7280)),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF6C4DF6),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            onPressed: () {
              final newHost = controller.text.trim();
              if (newHost.isNotEmpty) {
                AppConstants.serverHost = newHost;
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Server host set to: $newHost:5000'),
                    backgroundColor: const Color(0xFF6C4DF6),
                  ),
                );
              }
              Navigator.of(ctx).pop();
            },
            child: const Text('Save', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    // Theme-specific colors
    final scaffoldBg = isDark ? const Color(0xFF0B0F19) : Colors.white;
    final textBrand = isDark
        ? const Color(0xFFF8FAFC)
        : const Color(0xFF111827);
    final textHeading = isDark
        ? const Color(0xFFF8FAFC)
        : const Color(0xFF111827);
    final textSubtitle = isDark
        ? const Color(0xFFA7B0C0)
        : const Color(0xFF667085);
    final textRememberMe = isDark
        ? const Color(0xFFA7B0C0)
        : const Color(0xFF4B5563);
    final textForgot = isDark
        ? const Color(0xFF9B82FF)
        : const Color(0xFF6C4DF6);
    final dividerColor = isDark
        ? const Color(0xFF293244)
        : const Color(0xFFE5E7EB);
    final dividerText = isDark
        ? const Color(0xFFA7B0C0)
        : const Color(0xFF9CA3AF);
    final textSignUp = isDark
        ? const Color(0xFF9B82FF)
        : const Color(0xFF6C4DF6);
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
            // Background Gradient base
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
                    stops: const [0.0, 0.4, 1.0],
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

            // Static Form Content
            SafeArea(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final isKeyboardOpen =
                      MediaQuery.of(context).viewInsets.bottom > 0;
                  return SingleChildScrollView(
                    physics: isKeyboardOpen
                        ? const ClampingScrollPhysics()
                        : const NeverScrollableScrollPhysics(),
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
                                // TOP SECTION (Branding + 3D Illustration)
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const SizedBox(height: 8),

                                    // Row with Left: Chattrix Brand, Right: 3D Illustration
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
                                              // Logo
                                              GestureDetector(
                                                onTap:
                                                    _showServerSettingsDialog,
                                                child: const ChattrixLogo(
                                                  size: 52,
                                                ),
                                              ),
                                              const SizedBox(height: 4),

                                              // Brand Name: Chatt (White in dark / Dark navy in light) + rix (Purple)
                                              RichText(
                                                text: TextSpan(
                                                  style:
                                                      GoogleFonts.plusJakartaSans(
                                                        fontSize: 28,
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

                                              const SizedBox(height: 2),

                                              // Tagline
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

                                        // Right: 3D Character Illustration
                                        const LoginCharacterIllustration(
                                          size: 115,
                                        ),
                                      ],
                                    ),

                                    const SizedBox(height: 14),

                                    // Welcome Back Section
                                    Text(
                                      'Welcome Back!',
                                      style: GoogleFonts.plusJakartaSans(
                                        fontSize: 27,
                                        fontWeight: FontWeight.w800,
                                        letterSpacing: -0.5,
                                        color: textHeading,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      'Sign in to continue your\nconversations',
                                      style: GoogleFonts.inter(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w400,
                                        color: textSubtitle,
                                        height: 1.3,
                                      ),
                                    ),

                                    const SizedBox(height: 22),

                                    // Error Banner if server returned error
                                    if (authState.error != null)
                                      Container(
                                        margin: const EdgeInsets.only(
                                          bottom: 16,
                                        ),
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 14,
                                          vertical: 10,
                                        ),
                                        decoration: BoxDecoration(
                                          color: isDark
                                              ? const Color(0xFF33141E)
                                              : const Color(0xFFFEF2F2),
                                          borderRadius: BorderRadius.circular(
                                            14,
                                          ),
                                          border: Border.all(
                                            color: isDark
                                                ? const Color(0xFF7F1D1D)
                                                : const Color(0xFFFCA5A5),
                                          ),
                                        ),
                                        child: Row(
                                          children: [
                                            Icon(
                                              Icons.error_outline_rounded,
                                              color: isDark
                                                  ? const Color(0xFFFF6B6B)
                                                  : const Color(0xFFDC2626),
                                              size: 20,
                                            ),
                                            const SizedBox(width: 8),
                                            Expanded(
                                              child: Text(
                                                authState.error!,
                                                style: TextStyle(
                                                  color: isDark
                                                      ? const Color(0xFFFF6B6B)
                                                      : const Color(0xFFDC2626),
                                                  fontSize: 13,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),

                                    // 4. Email Field
                                    LoginTextField(
                                      controller: _emailController,
                                      label: 'Email',
                                      hintText: 'Enter your email address',
                                      prefixIcon: Icons.mail_outline_rounded,
                                      keyboardType: TextInputType.emailAddress,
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

                                    const SizedBox(height: 14),

                                    // 5. Password Field
                                    LoginTextField(
                                      controller: _passwordController,
                                      label: 'Password',
                                      hintText: 'Enter your password',
                                      prefixIcon: Icons.lock_outline_rounded,
                                      isPassword: true,
                                      textInputAction: TextInputAction.done,
                                      onFieldSubmitted: (_) => _handleSignIn(),
                                      validator: (val) {
                                        if (val == null || val.isEmpty) {
                                          return 'Please enter your password';
                                        }
                                        if (val.length < 6) {
                                          return 'Password must be at least 6 characters';
                                        }
                                        return null;
                                      },
                                    ),

                                    const SizedBox(height: 10),

                                    // 6 & 7: Remember Me Checkbox & Forgot Password
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Flexible(
                                          child: InkWell(
                                            onTap: () => setState(
                                              () => _rememberMe = !_rememberMe,
                                            ),
                                            borderRadius: BorderRadius.circular(
                                              8,
                                            ),
                                            child: Padding(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                    vertical: 4.0,
                                                    horizontal: 2.0,
                                                  ),
                                              child: Row(
                                                mainAxisSize: MainAxisSize.min,
                                                children: [
                                                  AnimatedContainer(
                                                    duration: const Duration(
                                                      milliseconds: 150,
                                                    ),
                                                    width: 20,
                                                    height: 20,
                                                    decoration: BoxDecoration(
                                                      color: _rememberMe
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
                                                          BorderRadius.circular(
                                                            6,
                                                          ),
                                                      border: Border.all(
                                                        color: _rememberMe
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
                                                    child: _rememberMe
                                                        ? const Icon(
                                                            Icons.check,
                                                            size: 14,
                                                            color: Colors.white,
                                                          )
                                                        : null,
                                                  ),
                                                  const SizedBox(width: 8),
                                                  Flexible(
                                                    child: Text(
                                                      'Remember me',
                                                      overflow:
                                                          TextOverflow.ellipsis,
                                                      style: GoogleFonts.inter(
                                                        fontSize: 13.5,
                                                        fontWeight:
                                                            FontWeight.w500,
                                                        color: textRememberMe,
                                                      ),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ),
                                        ),

                                        // Forgot Password
                                        InkWell(
                                          onTap: _onForgotPassword,
                                          borderRadius: BorderRadius.circular(
                                            6,
                                          ),
                                          child: Padding(
                                            padding: const EdgeInsets.symmetric(
                                              vertical: 4.0,
                                              horizontal: 4.0,
                                            ),
                                            child: Text(
                                              'Forgot Password?',
                                              style: GoogleFonts.inter(
                                                fontSize: 13.5,
                                                fontWeight: FontWeight.w600,
                                                color: textForgot,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),

                                    const SizedBox(height: 16),

                                    // 8. Sign In Button
                                    _buildSignInButton(
                                      authState.isLoading,
                                      isDark,
                                    ),

                                    const SizedBox(height: 16),

                                    // 11. OR Divider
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

                                    // Social Login Buttons (Google, Apple, Microsoft)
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

                                    const SizedBox(height: 16),

                                    // 12. Don't have an account? Sign Up
                                    Center(
                                      child: Wrap(
                                        crossAxisAlignment:
                                            WrapCrossAlignment.center,
                                        children: [
                                          Text(
                                            "Don't have an account? ",
                                            style: GoogleFonts.inter(
                                              fontSize: 14,
                                              color: textSubtitle,
                                              fontWeight: FontWeight.w500,
                                            ),
                                          ),
                                          GestureDetector(
                                            onTap: () {
                                              Navigator.of(context).push(
                                                MaterialPageRoute(
                                                  builder: (_) =>
                                                      const SignupScreen(),
                                                ),
                                              );
                                            },
                                            child: Text(
                                              'Sign Up',
                                              style: GoogleFonts.inter(
                                                fontSize: 14,
                                                color: textSignUp,
                                                fontWeight: FontWeight.w700,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),

                                // BOTTOM BRAND STATEMENT & ICON
                                Padding(
                                  padding: const EdgeInsets.only(
                                    top: 10,
                                    bottom: 8,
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

  /// Sign In Button with pill shape, shadow, right arrow, and loading state
  Widget _buildSignInButton(bool isLoading, bool isDark) {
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
              onTap: isLoading ? null : _handleSignIn,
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
                        'Sign In',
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
