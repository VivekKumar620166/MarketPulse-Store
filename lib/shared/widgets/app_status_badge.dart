import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_dimens.dart';

enum AppBadgeTone { success, warning, danger, info }

class AppStatusBadge extends StatelessWidget {
  final String label;
  final AppBadgeTone tone;

  const AppStatusBadge({
    super.key,
    required this.label,
    this.tone = AppBadgeTone.success,
  });

  @override
  Widget build(BuildContext context) {
    final (bg, fg) = switch (tone) {
      AppBadgeTone.success => (AppColors.accentEmeraldBg, AppColors.accentEmerald),
      AppBadgeTone.warning => (AppColors.warningAmberBg, AppColors.warningAmber),
      AppBadgeTone.danger => (AppColors.dangerRedBg, AppColors.dangerRed),
      AppBadgeTone.info => (AppColors.primaryIndigo.withValues(alpha: 0.16), AppColors.primaryIndigo),
    };

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimens.spaceSm,
        vertical: AppDimens.spaceXs,
      ),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppDimens.radiusChip),
      ),
      child: Text(
        label,
        style: TextStyle(color: fg, fontSize: 11, fontWeight: FontWeight.w700),
      ),
    );
  }
}
