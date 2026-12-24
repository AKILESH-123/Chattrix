import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:chattrix/core/services/api_service.dart';
import 'package:chattrix/screens/chats/chats_screen.dart';

/// Post-signup notification permission introduction screen.
/// Shown once after a new user registers. Saves choice to backend & local cache.
class NotificationPermissionScreen extends StatefulWidget {
  const NotificationPermissionScreen({super.key});

  @override
  State<NotificationPermissionScreen> createState() =>
      _NotificationPermissionScreenState();
}

class _NotificationPermissionScreenState
    extends State<NotificationPermissionScreen> {
  bool _submitting = false;

  Future<void> _handleChoice({required bool enable}) async {
    if (_submitting) return;
    setState(() => _submitting = true);

    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('chattrix_notif_onboarding_done', true);
      await prefs.setBool('chattrix_notif_enabled', enable);

      await ApiService().dio.put(
        '/notifications/preferences',
        data: {
          'push_enabled': enable,
          'message_notifications': enable,
          'group_notifications': enable,
          'audio_call_notifications': enable,
          'video_call_notifications': enable,
          'sound_enabled': enable,
          'vibration_enabled': enable,
          'show_message_preview': true,
        },
      );
    } catch (_) {
      // Never block onboarding if backend is temporarily unreachable
    } finally {
      if (mounted) {
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (_) => const ChatsScreen()),
          (_) => false,
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primary = Theme.of(context).colorScheme.primary;
    final textMain = Theme.of(context).colorScheme.onSurface;
    final textSub = isDark ? const Color(0xFF9CA3AF) : const Color(0xFF6B7280);

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 24),
          child: Column(
            children: [
              const Spacer(),
              Container(
                width: 112,
                height: 112,
                decoration: BoxDecoration(
                  color: primary.withValues(alpha: isDark ? 0.22 : 0.12),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: primary.withValues(alpha: 0.25),
                    width: 2,
                  ),
                ),
                child: Icon(
                  Icons.notifications_active_rounded,
                  size: 54,
                  color: primary,
                ),
              ),
              const SizedBox(height: 28),
              Text(
                'Never miss a message!',
                textAlign: TextAlign.center,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 26,
                  fontWeight: FontWeight.w800,
                  color: textMain,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'Enable notifications to know when your friends send you messages and call you on Chattrix.',
                textAlign: TextAlign.center,
                style: GoogleFonts.inter(
                  fontSize: 14.5,
                  height: 1.55,
                  color: textSub,
                ),
              ),
              const Spacer(),
              SizedBox(
                width: double.infinity,
                height: 54,
                child: ElevatedButton(
                  onPressed: _submitting ? null : () => _handleChoice(enable: true),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primary,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    elevation: 0,
                  ),
                  child: _submitting
                      ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.2,
                            color: Colors.white,
                          ),
                        )
                      : Text(
                          'Enable Notifications',
                          style: GoogleFonts.inter(
                            fontSize: 15.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: TextButton(
                  onPressed: _submitting ? null : () => _handleChoice(enable: false),
                  child: Text(
                    'Not Now',
                    style: GoogleFonts.inter(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w600,
                      color: textSub,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
