import 'package:flutter/material.dart';
import '../models/gps_status.dart';
import '../models/user_settings.dart';
import '../utils/app_strings.dart';

/// Modal dialog providing user-friendly location permission rationale and resolution actions.
class PermissionDialog extends StatelessWidget {
  final GpsStatus status;
  final VoidCallback onRequestPermission;
  final VoidCallback onOpenLocationSettings;
  final VoidCallback onOpenAppSettings;
  final AppStrings strings;

  const PermissionDialog({
    super.key,
    required this.status,
    required this.onRequestPermission,
    required this.onOpenLocationSettings,
    required this.onOpenAppSettings,
    this.strings = const AppStrings(AppLanguage.tr),
  });

  /// Displays the rationale or resolution modal.
  static Future<void> show(
    BuildContext context, {
    required GpsStatus status,
    required VoidCallback onRequestPermission,
    required VoidCallback onOpenLocationSettings,
    required VoidCallback onOpenAppSettings,
    AppStrings strings = const AppStrings(AppLanguage.tr),
  }) {
    return showDialog(
      context: context,
      builder: (ctx) => PermissionDialog(
        status: status,
        strings: strings,
        onRequestPermission: () {
          Navigator.of(ctx).pop();
          onRequestPermission();
        },
        onOpenLocationSettings: () {
          Navigator.of(ctx).pop();
          onOpenLocationSettings();
        },
        onOpenAppSettings: () {
          Navigator.of(ctx).pop();
          onOpenAppSettings();
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final title = strings.permissionTitle(status);
    final message = strings.permissionMessage(status);
    final primaryButtonText = strings.permissionButton(status);
    VoidCallback primaryAction = onRequestPermission;
    IconData icon = Icons.location_on_rounded;

    if (status == GpsStatus.disabled) {
      primaryAction = onOpenLocationSettings;
      icon = Icons.location_disabled_rounded;
    } else if (status == GpsStatus.permissionPermanentlyDenied) {
      primaryAction = onOpenAppSettings;
      icon = Icons.settings_rounded;
    } else if (status == GpsStatus.permissionDenied) {
      primaryAction = onRequestPermission;
      icon = Icons.lock_outline_rounded;
    }

    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: Row(
        children: [
          Icon(icon, color: Theme.of(context).colorScheme.primary),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              title,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
      content: Text(
        message,
        style: const TextStyle(fontSize: 14, height: 1.4),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(strings.cancel),
        ),
        FilledButton(
          onPressed: primaryAction,
          child: Text(primaryButtonText),
        ),
      ],
    );
  }
}
