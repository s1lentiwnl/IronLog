import 'package:flutter/material.dart';

import '../../model/Model.dart';
import '../../model/objects/PlannedExercise.dart';
import '../../model/support/Constants.dart';
import '../aspects/AppColors.dart';
import '../aspects/TextStyles.dart';
import '../widgets/ExerciseCard.dart';
import '../widgets/WeekDaySelector.dart';
import '../widgets/dialogs/AddExerciseDialog.dart';

class WorkoutPlanner extends StatefulWidget {
  const WorkoutPlanner({super.key});

  @override
  State<WorkoutPlanner> createState() => _WorkoutPlannerState();
}

class _WorkoutPlannerState extends State<WorkoutPlanner> {
  void _onModelChanged() {
    if (mounted) {
      setState(() {});
    }
  }

  @override
  void initState() {
    super.initState();
    Model.sharedInstance.addListener(_onModelChanged);
  }

  @override
  void dispose() {
    Model.sharedInstance.removeListener(_onModelChanged);
    super.dispose();
  }

  Future<void> _openAddExerciseDialog() async {
    final Model model = Model.sharedInstance;
    final int selectedDay = model.selectedDayOfWeek;
    final String previousSplitName = model.currentDaySplitName;
    final bool hadExistingExercises =
        model.plannedExercisesForSelectedDay.isNotEmpty;
    final String dayLabel = Constants.weekDayFullLabels[selectedDay] ?? '';

    await AddExerciseDialog.show(
      context,
      initialSplitName: previousSplitName,
      dayLabel: dayLabel,
      onConfirm: (
        String splitName,
        String exerciseName,
        int sets,
        int reps,
        int restSeconds,
      ) async {
        final PlannedExercise plannedExercise = PlannedExercise(
          dayOfWeek: selectedDay,
          splitName: splitName,
          exerciseName: exerciseName,
          targetSets: sets,
          targetReps: reps,
          restSeconds: restSeconds,
        );
        await model.addPlannedExercise(plannedExercise);
        if (hadExistingExercises && splitName != previousSplitName) {
          await model.updateSplitNameForDay(selectedDay, splitName);
        }
      },
    );
  }

  Future<void> _openRenameSplitDialog() async {
    final Model model = Model.sharedInstance;
    final int selectedDay = model.selectedDayOfWeek;

    final String? updatedSplitName = await showDialog<String>(
      context: context,
      builder: (BuildContext dialogContext) {
        return _RenameSplitDialog(initialSplitName: model.currentDaySplitName);
      },
    );

    if (updatedSplitName != null && updatedSplitName.trim().isNotEmpty) {
      await model.updateSplitNameForDay(selectedDay, updatedSplitName.trim());
    }
  }

  Future<void> _openClearDayConfirmationDialog() async {
    final Model model = Model.sharedInstance;
    final int selectedDay = model.selectedDayOfWeek;
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final Color dialogBg =
        isDark ? AppColors.surfaceDark : AppColors.cardWhite;

    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          backgroundColor: dialogBg,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: Text(
            Constants.labelClearDayTitle,
            style:
                isDark ? TextStyles.headingSmallDark : TextStyles.headingSmall,
          ),
          content: Text(
            Constants.labelClearDayMessage,
            style: isDark
                ? TextStyles.bodySecondaryDark
                : TextStyles.bodySecondary,
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: Text(
                Constants.labelCancel,
                style:
                    isDark ? TextStyles.bodyMediumDark : TextStyles.bodyMedium,
              ),
            ),
            ElevatedButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.error,
                foregroundColor: AppColors.textOnDark,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text(
                Constants.labelClear,
                style: TextStyles.buttonLabelOnDark,
              ),
            ),
          ],
        );
      },
    );

    if (confirmed == true) {
      await model.clearDayPlan(selectedDay);
    }
  }

  Widget _buildHeader(Model model, bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          Constants.appName,
          style: isDark ? TextStyles.brandLabelDark : TextStyles.brandLabel,
        ),
        const SizedBox(height: 4),
        Text(
          Constants.labelNavPlanner,
          style: isDark ? TextStyles.headingLargeDark : TextStyles.headingLarge,
        ),
        const SizedBox(height: 4),
        Text(
          Constants.labelPlannerSubtitle,
          style:
              isDark ? TextStyles.bodySecondaryDark : TextStyles.bodySecondary,
        ),
        const SizedBox(height: 16),
        WeekDaySelector(
          selectedDay: model.selectedDayOfWeek,
          onDaySelected: (int day) {
            model.selectDayOfWeek(day);
          },
        ),
      ],
    );
  }

  Widget _buildDaySummaryBanner(Model model, bool isDark) {
    final List<PlannedExercise> exercises = model.plannedExercisesForSelectedDay;
    final String dayFullLabel =
        Constants.weekDayFullLabels[model.selectedDayOfWeek] ?? '';

    if (exercises.isEmpty) {
      return _buildRestDayBanner(dayFullLabel, isDark);
    }

    final String rawSplit = model.currentDaySplitName;
    final String displaySplit = rawSplit.isEmpty
        ? Constants.labelDefaultSplit
        : rawSplit.toUpperCase();
    final int exerciseCount = exercises.length;
    final String countLabel = exerciseCount == 1
        ? '$exerciseCount ${Constants.labelExerciseSingular}'
        : '$exerciseCount ${Constants.labelExercisePlural}';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isDark ? AppColors.cardSlateDark : AppColors.slateNavy,
        borderRadius: BorderRadius.circular(22),
        border: isDark ? Border.all(color: AppColors.cardBorderDark) : null,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  dayFullLabel.toUpperCase(),
                  style: TextStyles.heroOverline,
                ),
                const SizedBox(height: 6),
                Text(
                  displaySplit,
                  style: TextStyles.heroSplitTitle,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 6),
                Text(
                  countLabel,
                  style: TextStyles.heroSubtitle,
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                decoration: BoxDecoration(
                  color: AppColors.softSurfaceOnDark,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: IconButton(
                  tooltip: Constants.labelRenameSplitTooltip,
                  onPressed: _openRenameSplitDialog,
                  icon: const Icon(
                    Icons.edit_outlined,
                    size: 20,
                    color: AppColors.textOnDark,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                decoration: BoxDecoration(
                  color: AppColors.softSurfaceOnDark,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: IconButton(
                  tooltip: Constants.labelClearDayTooltip,
                  onPressed: _openClearDayConfirmationDialog,
                  icon: const Icon(
                    Icons.delete_sweep_outlined,
                    size: 20,
                    color: AppColors.accentPill,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildRestDayBanner(String dayFullLabel, bool isDark) {
    final Color cardColor =
        isDark ? AppColors.surfaceDark : AppColors.cardWhite;
    final Color borderColor =
        isDark ? AppColors.cardBorderDark : AppColors.cardBorderLight;
    final Color iconBgColor =
        isDark ? AppColors.iconBadgeDark : AppColors.iconBadgeLight;
    final Color iconColor =
        isDark ? AppColors.accentPill : AppColors.slateNavy;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(22),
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
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: iconBgColor,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(
              Icons.self_improvement_rounded,
              size: 24,
              color: iconColor,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (dayFullLabel.isNotEmpty) ...[
                  Text(
                    dayFullLabel.toUpperCase(),
                    style:
                        isDark ? TextStyles.captionDark : TextStyles.caption,
                  ),
                  const SizedBox(height: 2),
                ],
                Text(
                  Constants.labelPlannerRestDayTitle,
                  style: isDark
                      ? TextStyles.headingSmallDark
                      : TextStyles.headingSmall,
                ),
                const SizedBox(height: 4),
                Text(
                  Constants.labelPlannerRestDaySubtitle,
                  style: isDark
                      ? TextStyles.bodySecondaryDark
                      : TextStyles.bodySecondary,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildExercisesList(Model model, bool isDark) {
    final List<PlannedExercise> exercises = model.plannedExercisesForSelectedDay;

    if (exercises.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 28),
          child: Text(
            Constants.labelPlannerRestDayHint,
            textAlign: TextAlign.center,
            style: isDark
                ? TextStyles.bodySecondaryDark
                : TextStyles.bodySecondary,
          ),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
      itemCount: exercises.length,
      itemBuilder: (BuildContext context, int index) {
        final PlannedExercise exercise = exercises[index];
        return Padding(
          padding: EdgeInsets.only(
            bottom: index == exercises.length - 1 ? 0 : 12,
          ),
          child: ExerciseCard(
            exerciseName: exercise.exerciseName,
            targetSets: exercise.targetSets,
            targetReps: exercise.targetReps,
            restSeconds: exercise.restSeconds,
            trailing: IconButton(
              tooltip: Constants.labelDeleteExerciseTooltip,
              onPressed: exercise.id == null
                  ? null
                  : () {
                      model.deletePlannedExercise(exercise.id!);
                    },
              icon: const Icon(
                Icons.delete_outline_rounded,
                size: 20,
                color: AppColors.error,
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildAddExerciseFooter(bool isDark) {
    final Color borderColor =
        isDark ? AppColors.cardBorderDark : AppColors.cardBorderLight;

    return Container(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 14),
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(color: borderColor),
        ),
      ),
      child: SizedBox(
        width: double.infinity,
        child: ElevatedButton.icon(
          onPressed: _openAddExerciseDialog,
          style: ElevatedButton.styleFrom(
            backgroundColor:
                isDark ? AppColors.accentPill : AppColors.slateNavy,
            foregroundColor:
                isDark ? AppColors.textPrimary : AppColors.textOnDark,
            elevation: 0,
            padding: const EdgeInsets.symmetric(vertical: 15),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
            ),
          ),
          icon: const Icon(Icons.add_rounded, size: 20),
          label: Text(
            Constants.labelAddExercise,
            style: isDark
                ? TextStyles.pillLabel
                : TextStyles.buttonLabelOnDark,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final Model model = Model.sharedInstance;
    final bool isDark = Theme.of(context).brightness == Brightness.dark;

    return SafeArea(
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHeader(model, isDark),
                const SizedBox(height: 18),
                _buildDaySummaryBanner(model, isDark),
              ],
            ),
          ),
          Expanded(
            child: _buildExercisesList(model, isDark),
          ),
          _buildAddExerciseFooter(isDark),
        ],
      ),
    );
  }
}

class _RenameSplitDialog extends StatefulWidget {
  final String initialSplitName;

  const _RenameSplitDialog({required this.initialSplitName});

  @override
  State<_RenameSplitDialog> createState() => _RenameSplitDialogState();
}

class _RenameSplitDialogState extends State<_RenameSplitDialog> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _splitController;

  @override
  void initState() {
    super.initState();
    _splitController = TextEditingController(text: widget.initialSplitName);
  }

  @override
  void dispose() {
    _splitController.dispose();
    super.dispose();
  }

  void _submit() {
    final FormState? formState = _formKey.currentState;
    if (formState == null || !formState.validate()) {
      return;
    }
    Navigator.of(context).pop(_splitController.text.trim());
  }

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final Color dialogBg =
        isDark ? AppColors.surfaceDark : AppColors.cardWhite;
    final Color borderColor =
        isDark ? AppColors.cardBorderDark : AppColors.cardBorderLight;
    final Color fillColor =
        isDark ? AppColors.backgroundDark : AppColors.backgroundLight;
    final Color focusedColor =
        isDark ? AppColors.accentPill : AppColors.slateNavy;

    return AlertDialog(
      backgroundColor: dialogBg,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
      title: Text(
        Constants.labelRenameSplitTitle,
        style: isDark ? TextStyles.headingSmallDark : TextStyles.headingSmall,
      ),
      content: Form(
        key: _formKey,
        child: TextFormField(
          controller: _splitController,
          autofocus: true,
          textCapitalization: TextCapitalization.words,
          textInputAction: TextInputAction.done,
          onFieldSubmitted: (_) => _submit(),
          style: isDark ? TextStyles.bodyMediumDark : TextStyles.bodyMedium,
          decoration: InputDecoration(
            hintText: Constants.labelRenameSplitHint,
            hintStyle: isDark
                ? TextStyles.bodySecondaryDark
                : TextStyles.bodySecondary,
            errorStyle: TextStyles.caption.copyWith(color: AppColors.error),
            filled: true,
            fillColor: fillColor,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 12,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide(color: borderColor),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide(color: borderColor),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide(color: focusedColor, width: 1.5),
            ),
          ),
          validator: (String? value) {
            if (value == null || value.trim().isEmpty) {
              return Constants.labelRenameSplitEmptyError;
            }
            return null;
          },
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(
            Constants.labelCancel,
            style: isDark ? TextStyles.bodyMediumDark : TextStyles.bodyMedium,
          ),
        ),
        ElevatedButton(
          onPressed: _submit,
          style: ElevatedButton.styleFrom(
            backgroundColor:
                isDark ? AppColors.accentPill : AppColors.slateNavy,
            foregroundColor:
                isDark ? AppColors.textPrimary : AppColors.textOnDark,
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          child: Text(
            Constants.labelSave,
            style: isDark
                ? TextStyles.pillLabel
                : TextStyles.buttonLabelOnDark,
          ),
        ),
      ],
    );
  }
}
