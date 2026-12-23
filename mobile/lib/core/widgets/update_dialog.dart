import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';

class AppUpdateInfo {
  final String latestVersion;
  final int latestBuildNumber;
  final String minimumSupportedVersion;
  final int minimumSupportedBuildNumber;
  final String downloadUrl;
  final List<String> releaseNotes;
  final bool forceUpdate;
  final String? releaseDate;

  AppUpdateInfo({
    required this.latestVersion,
    required this.latestBuildNumber,
    required this.minimumSupportedVersion,
    required this.minimumSupportedBuildNumber,
    required this.downloadUrl,
    required this.releaseNotes,
    required this.forceUpdate,
    this.releaseDate,
  });

  factory AppUpdateInfo.fromJson(Map<String, dynamic> json) {
    final notesRaw = json['releaseNotes'];
    final notes = notesRaw is List
        ? notesRaw.map((e) => e.toString()).toList()
        : <String>[];
    return AppUpdateInfo(
      latestVersion: (json['latestVersion'] ?? '1.0.0').toString(),
      latestBuildNumber: (json['latestBuildNumber'] is int)
          ? json['latestBuildNumber']
          : int.tryParse(json['latestBuildNumber']?.toString() ?? '1') ?? 1,
      minimumSupportedVersion:
          (json['minimumSupportedVersion'] ?? '1.0.0').toString(),
      minimumSupportedBuildNumber: (json['minimumSupportedBuildNumber'] is int)
          ? json['minimumSupportedBuildNumber']
          : int.tryParse(json['minimumSupportedBuildNumber']?.toString() ?? '1') ?? 1,
      downloadUrl: (json['downloadUrl'] ?? '').toString(),
      releaseNotes: notes,
      forceUpdate: json['forceUpdate'] == true,
      releaseDate: json['releaseDate']?.toString(),
    );
  }

  /// Proper semantic version comparison returning true if [latest] > [current].
  static bool isNewerVersion(
    String currentVersion,
    int currentBuild,
    String latestVersion,
    int latestBuild,
  ) {
    final curParts = currentVersion.split('.').map((e) => int.tryParse(e) ?? 0).toList();
    final latParts = latestVersion.split('.').map((e) => int.tryParse(e) ?? 0).toList();
    final len = curParts.length > latParts.length ? curParts.length : latParts.length;
    for (var i = 0; i < len; i++) {
      final c = i < curParts.length ? curParts[i] : 0;
      final l = i < latParts.length ? latParts[i] : 0;
      if (l > c) return true;
      if (l < c) return false;
    }
    return latestBuild > currentBuild;
  }
}

class UpdateDialog extends StatelessWidget {
  final String currentVersion;
  final AppUpdateInfo info;

  const UpdateDialog({
    super.key,
    required this.currentVersion,
    required this.info,
  });

  static Future<void> show(
    BuildContext context, {
    required String currentVersion,
    required AppUpdateInfo info,
  }) {
    return showDialog(
      context: context,
      barrierDismissible: !info.forceUpdate,
      builder: (_) => PopScope(
        canPop: !info.forceUpdate,
        child: UpdateDialog(currentVersion: currentVersion, info: info),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isMandatory = info.forceUpdate;
    return Dialog(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                color: const Color(0xFF7138E8).withValues(alpha: 0.12),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.system_update_rounded,
                color: Color(0xFF7138E8),
                size: 32,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              isMandatory ? 'Update Required' : 'Update Available!',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 20,
                fontWeight: FontWeight.w800,
                color: const Color(0xFF202033),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              isMandatory
                  ? 'Please update Chattrix to version ${info.minimumSupportedVersion} or newer to continue.'
                  : 'A new version of Chattrix is available. Update now to enjoy the latest features and improvements.',
              textAlign: TextAlign.center,
              style: GoogleFonts.inter(
                fontSize: 13,
                color: const Color(0xFF77778A),
                height: 1.4,
              ),
            ),
            const SizedBox(height: 16),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFF7F4FF),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _VersionStat(label: 'Current', value: currentVersion),
                  const Icon(Icons.arrow_forward_rounded, size: 16, color: Color(0xFF7138E8)),
                  _VersionStat(label: 'Latest', value: info.latestVersion),
                ],
              ),
            ),
            if (info.releaseNotes.isNotEmpty) ...[
              const SizedBox(height: 14),
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  "What's New",
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF202033),
                  ),
                ),
              ),
              const SizedBox(height: 6),
              ...info.releaseNotes.map(
                (note) => Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('• ', style: TextStyle(color: Color(0xFF7138E8), fontWeight: FontWeight.bold)),
                      Expanded(
                        child: Text(
                          note,
                          style: GoogleFonts.inter(fontSize: 12.5, color: const Color(0xFF4B5563)),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              height: 46,
              child: ElevatedButton.icon(
                onPressed: () async {
                  if (info.downloadUrl.isNotEmpty) {
                    final uri = Uri.parse(info.downloadUrl);
                    if (await canLaunchUrl(uri)) {
                      await launchUrl(uri, mode: LaunchMode.externalApplication);
                    }
                  }
                },
                icon: const Icon(Icons.download_rounded, size: 18),
                label: const Text('Download Update'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF7138E8),
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                ),
              ),
            ),
            if (!isMandatory) ...[
              const SizedBox(height: 8),
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: Text(
                  'Maybe Later',
                  style: GoogleFonts.inter(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF77778A),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _VersionStat extends StatelessWidget {
  final String label;
  final String value;
  const _VersionStat({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(label, style: GoogleFonts.inter(fontSize: 11, color: const Color(0xFF77778A))),
        const SizedBox(height: 2),
        Text(
          value,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 14,
            fontWeight: FontWeight.w700,
            color: const Color(0xFF202033),
          ),
        ),
      ],
    );
  }
}
