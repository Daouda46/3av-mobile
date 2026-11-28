import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_theme.dart';

/// Notifications homogènes (remplace les Get.snackbar disparates).
class AppFeedback {
  AppFeedback._();

  static void success(String message, {String title = 'Succès'}) =>
      _show(title, message, AppColors.success, Icons.check_circle_rounded);

  static void error(String message, {String title = 'Erreur'}) =>
      _show(title, message, AppColors.danger, Icons.error_rounded);

  static void info(String message, {String title = 'Information'}) =>
      _show(title, message, AppColors.primary, Icons.info_rounded);

  static void _show(String title, String message, Color color, IconData icon) {
    if (Get.isSnackbarOpen) Get.closeAllSnackbars();
    Get.snackbar(
      title,
      message,
      snackPosition: SnackPosition.TOP,
      backgroundColor: Colors.white,
      colorText: AppColors.ink,
      margin: const EdgeInsets.all(16),
      borderRadius: 18,
      borderColor: color.withOpacity(0.25),
      borderWidth: 1,
      boxShadows: [
        BoxShadow(color: color.withOpacity(0.18), blurRadius: 24, offset: const Offset(0, 8)),
      ],
      icon: Padding(
        padding: const EdgeInsets.only(left: 8),
        child: Icon(icon, color: color, size: 28),
      ),
      titleText: Text(title, style: AppTheme.font(size: 15, weight: FontWeight.w800)),
      messageText: Text(message, style: AppTheme.font(size: 13, color: AppColors.body)),
      duration: const Duration(seconds: 3),
      animationDuration: const Duration(milliseconds: 350),
    );
  }

  /// Boîte de confirmation stylée. Renvoie `true` si l'utilisateur confirme.
  static Future<bool> confirm(
    BuildContext context, {
    required String title,
    required String message,
    String confirmLabel = 'Confirmer',
    String cancelLabel = 'Annuler',
    IconData icon = Icons.help_rounded,
    Color color = AppColors.primary,
  }) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (ctx) => Dialog(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 28, 24, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(color: color.withOpacity(0.12), shape: BoxShape.circle),
                child: Icon(icon, color: color, size: 34),
              ),
              const SizedBox(height: 18),
              Text(title, textAlign: TextAlign.center, style: AppTheme.font(size: 20, weight: FontWeight.w800)),
              const SizedBox(height: 8),
              Text(
                message,
                textAlign: TextAlign.center,
                style: AppTheme.font(size: 14, color: AppColors.body, weight: FontWeight.w400, height: 1.5),
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(ctx, false),
                      child: Text(cancelLabel),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(backgroundColor: color),
                      onPressed: () => Navigator.pop(ctx, true),
                      child: Text(confirmLabel),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
    return result ?? false;
  }
}
