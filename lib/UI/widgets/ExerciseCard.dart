import 'package:flutter/material.dart';

import '../../model/support/Constants.dart';
import '../aspects/AppColors.dart';
import '../aspects/TextStyles.dart';

class ExerciseCard extends StatelessWidget {
  final String exerciseName;
  final int targetSets;
  final int targetReps;
  final int restSeconds;
  final String? badgeText;
  final Widget? trailing;
  final Widget? footerWidget;
  final VoidCallback? onTap;

  const ExerciseCard({
    super.key,
    required this.exerciseName,
    required this.targetSets,
    required this.targetReps,
    required this.restSeconds,
    this.badgeText,
    this.trailing,
    this.footerWidget,
    this.onTap,
  });

  String _formatRestDuration(int seconds) {
    if (seconds < 0) {
      return '0s';
    }
    if (seconds < 120) {
      return '${seconds}s';
    }
    final int minutes = seconds ~/ 60;
    final int remainingSeconds = seconds % 60;
    final String paddedSeconds = remainingSeconds.toString().padLeft(2, '0');
    return '${minutes}m ${paddedSeconds}s';
  }

  Widget _buildMetricPill({
    required IconData icon,
    required String label,
    required bool isDark,
  }) {
    final Color bgColor =
        isDark ? AppColors.iconBadgeDark : AppColors.iconBadgeLight;
    final Color iconColor =
        isDark ? AppColors.accentPill : AppColors.slateNavy;
    final TextStyle textStyle =
        isDark ? TextStyles.captionDark : TextStyles.caption;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 14,
            color: iconColor,
          ),
          const SizedBox(width: 6),
          Text(
            label,
            style: textStyle,
          ),
        ],
      ),
    );
  }

  Widget _buildBadge(String text, bool isDark) {
    final Color badgeBg =
        isDark ? AppColors.accentPillDark : AppColors.accentPill;
    final TextStyle badgeStyle = isDark
        ? TextStyles.captionDark.copyWith(
            color: AppColors.textPrimaryDark,
            fontWeight: FontWeight.w700,
          )
        : TextStyles.pillLabel;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: badgeBg,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        text,
        style: badgeStyle,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final Color cardColor =
        isDark ? AppColors.surfaceDark : AppColors.cardWhite;
    final Color borderColor =
        isDark ? AppColors.cardBorderDark : AppColors.cardBorderLight;
    final Color iconBgColor =
        isDark ? AppColors.iconBadgeDark : AppColors.iconBadgeLight;
    final Color iconColor =
        isDark ? AppColors.accentPill : AppColors.slateNavy;

    final bool hasBadge = badgeText != null && badgeText!.trim().isNotEmpty;
    final String setsLabel =
        targetSets == 1 ? Constants.labelSetSingular : Constants.labelSetPlural;
    final String volumeText =
        '$targetSets $setsLabel × $targetReps ${Constants.labelRepsShort}';
    final String restText = _formatRestDuration(restSeconds);

    return Material(
      color: cardColor,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: borderColor),
            boxShadow: isDark
                ? null
                : const [
                    BoxShadow(
                      color: AppColors.cardShadowLight,
                      blurRadius: 12,
                      offset: Offset(0, 4),
                    ),
                  ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (hasBadge) ...[
                _buildBadge(badgeText!.trim(), isDark),
                const SizedBox(height: 10),
              ],
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: iconBgColor,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      Icons.fitness_center_rounded,
                      size: 20,
                      color: iconColor,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      exerciseName,
                      style: isDark
                          ? TextStyles.headingSmallDark
                          : TextStyles.headingSmall,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  if (trailing != null) ...[
                    const SizedBox(width: 8),
                    trailing!,
                  ],
                ],
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _buildMetricPill(
                    icon: Icons.repeat_rounded,
                    label: volumeText,
                    isDark: isDark,
                  ),
                  _buildMetricPill(
                    icon: Icons.timer_outlined,
                    label: restText,
                    isDark: isDark,
                  ),
                ],
              ),
              if (footerWidget != null) ...[
                const SizedBox(height: 14),
                Divider(
                  height: 1,
                  thickness: 1,
                  color: borderColor,
                ),
                const SizedBox(height: 12),
                footerWidget!,
              ],
            ],
          ),
        ),
      ),
    );
  }
}
