import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../model/support/Constants.dart';
import '../../aspects/AppColors.dart';
import '../../aspects/TextStyles.dart';

class AddExerciseDialog extends StatefulWidget {
  final String initialSplitName;
  final String? dayLabel;
  final void Function(
    String splitName,
    String exerciseName,
    int sets,
    int reps,
    int restSeconds,
  ) onConfirm;

  const AddExerciseDialog({
    super.key,
    this.initialSplitName = '',
    this.dayLabel,
    required this.onConfirm,
  });

  static Future<void> show(
    BuildContext context, {
    String initialSplitName = '',
    String? dayLabel,
    required void Function(
      String splitName,
      String exerciseName,
      int sets,
      int reps,
      int restSeconds,
    ) onConfirm,
  }) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: isDark ? AppColors.surfaceDark : AppColors.cardWhite,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (BuildContext sheetContext) {
        return AddExerciseDialog(
          initialSplitName: initialSplitName,
          dayLabel: dayLabel,
          onConfirm: onConfirm,
        );
      },
    );
  }

  @override
  State<AddExerciseDialog> createState() => _AddExerciseDialogState();
}

class _AddExerciseDialogState extends State<AddExerciseDialog> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  late final TextEditingController _splitController;
  late final TextEditingController _exerciseNameController;
  late final TextEditingController _setsController;
  late final TextEditingController _repsController;
  late final TextEditingController _restController;

  int? _selectedRestPreset = Constants.defaultRestSeconds;

  @override
  void initState() {
    super.initState();
    _splitController = TextEditingController(text: widget.initialSplitName);
    _exerciseNameController = TextEditingController();
    _setsController = TextEditingController(
      text: Constants.defaultTargetSets.toString(),
    );
    _repsController = TextEditingController(
      text: Constants.defaultTargetReps.toString(),
    );
    _restController = TextEditingController(
      text: Constants.defaultRestSeconds.toString(),
    );
  }

  @override
  void dispose() {
    _splitController.dispose();
    _exerciseNameController.dispose();
    _setsController.dispose();
    _repsController.dispose();
    _restController.dispose();
    super.dispose();
  }

  void _onRestPresetSelected(int presetSeconds) {
    setState(() {
      _selectedRestPreset = presetSeconds;
      _restController.text = presetSeconds.toString();
      _restController.selection = TextSelection.fromPosition(
        TextPosition(offset: _restController.text.length),
      );
    });
  }

  void _onRestTextChanged(String value) {
    final int? parsed = int.tryParse(value.trim());
    final int? matchingPreset =
        parsed != null && Constants.restSecondsPresets.contains(parsed)
            ? parsed
            : null;
    if (matchingPreset != _selectedRestPreset) {
      setState(() {
        _selectedRestPreset = matchingPreset;
      });
    }
  }

  void _handleSubmit() {
    final FormState? formState = _formKey.currentState;
    if (formState == null || !formState.validate()) {
      return;
    }

    final String splitName = _splitController.text.trim();
    final String exerciseName = _exerciseNameController.text.trim();
    final int sets = int.parse(_setsController.text.trim());
    final int reps = int.parse(_repsController.text.trim());
    final int restSeconds = int.parse(_restController.text.trim());

    widget.onConfirm(splitName, exerciseName, sets, reps, restSeconds);
    Navigator.of(context).pop();
  }

  InputDecoration _buildInputDecoration({
    required String label,
    required String hint,
    required bool isDark,
    IconData? prefixIcon,
  }) {
    final Color borderColor =
        isDark ? AppColors.cardBorderDark : AppColors.cardBorderLight;
    final Color fillColor =
        isDark ? AppColors.backgroundDark : AppColors.backgroundLight;
    final Color focusedColor =
        isDark ? AppColors.accentPill : AppColors.slateNavy;
    final Color iconColor =
        isDark ? AppColors.textSecondaryDark : AppColors.textSecondary;

    return InputDecoration(
      labelText: label,
      hintText: hint,
      labelStyle: isDark ? TextStyles.captionDark : TextStyles.caption,
      hintStyle:
          isDark ? TextStyles.bodySecondaryDark : TextStyles.bodySecondary,
      errorStyle: TextStyles.caption.copyWith(color: AppColors.error),
      prefixIcon: prefixIcon != null
          ? Icon(prefixIcon, size: 18, color: iconColor)
          : null,
      filled: true,
      fillColor: fillColor,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 14,
        vertical: 14,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: borderColor),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: borderColor),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: focusedColor, width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: AppColors.error),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: AppColors.error, width: 1.5),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final double bottomInset = MediaQuery.of(context).viewInsets.bottom;
    final Color borderColor =
        isDark ? AppColors.cardBorderDark : AppColors.cardBorderLight;
    final TextStyle inputTextStyle =
        isDark ? TextStyles.bodyMediumDark : TextStyles.bodyMedium;
    final String subtitleText =
        widget.dayLabel != null && widget.dayLabel!.trim().isNotEmpty
            ? '${widget.dayLabel} · ${Constants.labelAddExerciseDialogSubtitle}'
            : Constants.labelAddExerciseDialogSubtitle;

    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(20, 12, 20, bottomInset + 20),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: borderColor,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: isDark
                          ? AppColors.accentPillDark
                          : AppColors.accentPill,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.add_rounded,
                      size: 22,
                      color: isDark
                          ? AppColors.textPrimaryDark
                          : AppColors.slateNavy,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      Constants.labelAddExerciseDialogTitle,
                      style: isDark
                          ? TextStyles.headingSmallDark
                          : TextStyles.headingSmall,
                    ),
                  ),
                  IconButton(
                    tooltip: Constants.labelClose,
                    onPressed: () => Navigator.of(context).pop(),
                    icon: Icon(
                      Icons.close_rounded,
                      color: isDark
                          ? AppColors.textSecondaryDark
                          : AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                subtitleText,
                style: isDark
                    ? TextStyles.bodySecondaryDark
                    : TextStyles.bodySecondary,
              ),
              const SizedBox(height: 18),
              TextFormField(
                controller: _splitController,
                textCapitalization: TextCapitalization.words,
                textInputAction: TextInputAction.next,
                style: inputTextStyle,
                decoration: _buildInputDecoration(
                  label: Constants.labelFieldSplitName,
                  hint: Constants.labelFieldSplitHint,
                  isDark: isDark,
                  prefixIcon: Icons.label_outline_rounded,
                ),
                validator: (String? value) {
                  if (value == null || value.trim().isEmpty) {
                    return Constants.labelFieldSplitError;
                  }
                  return null;
                },
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _exerciseNameController,
                textCapitalization: TextCapitalization.sentences,
                textInputAction: TextInputAction.next,
                style: inputTextStyle,
                decoration: _buildInputDecoration(
                  label: Constants.labelFieldExerciseName,
                  hint: Constants.labelFieldExerciseHint,
                  isDark: isDark,
                  prefixIcon: Icons.fitness_center_rounded,
                ),
                validator: (String? value) {
                  if (value == null || value.trim().isEmpty) {
                    return Constants.labelFieldExerciseError;
                  }
                  return null;
                },
              ),
              const SizedBox(height: 14),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _setsController,
                      keyboardType: TextInputType.number,
                      textInputAction: TextInputAction.next,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      style: inputTextStyle,
                      decoration: _buildInputDecoration(
                        label: Constants.labelFieldSets,
                        hint: Constants.defaultTargetSets.toString(),
                        isDark: isDark,
                      ),
                      validator: (String? value) {
                        final int? parsed = int.tryParse(value?.trim() ?? '');
                        if (parsed == null || parsed <= 0) {
                          return Constants.labelFieldSetsError;
                        }
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextFormField(
                      controller: _repsController,
                      keyboardType: TextInputType.number,
                      textInputAction: TextInputAction.next,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      style: inputTextStyle,
                      decoration: _buildInputDecoration(
                        label: Constants.labelFieldReps,
                        hint: Constants.defaultTargetReps.toString(),
                        isDark: isDark,
                      ),
                      validator: (String? value) {
                        final int? parsed = int.tryParse(value?.trim() ?? '');
                        if (parsed == null || parsed <= 0) {
                          return Constants.labelFieldRepsError;
                        }
                        return null;
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Text(
                Constants.labelRestPresetsTitle,
                style: isDark ? TextStyles.captionDark : TextStyles.caption,
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: Constants.restSecondsPresets.map((int preset) {
                  final bool isSelected = _selectedRestPreset == preset;
                  final Color chipBg = isDark
                      ? AppColors.backgroundDark
                      : AppColors.backgroundLight;
                  final Color selectedBg =
                      isDark ? AppColors.accentPill : AppColors.slateNavy;
                  final TextStyle chipLabelStyle = isSelected
                      ? (isDark
                          ? TextStyles.pillLabel
                          : TextStyles.buttonLabelOnDark)
                      : (isDark ? TextStyles.captionDark : TextStyles.caption);

                  return ChoiceChip(
                    label: Text('${preset}s'),
                    selected: isSelected,
                    showCheckmark: false,
                    backgroundColor: chipBg,
                    selectedColor: selectedBg,
                    labelStyle: chipLabelStyle,
                    side: BorderSide(
                      color: isSelected ? selectedBg : borderColor,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    onSelected: (_) => _onRestPresetSelected(preset),
                  );
                }).toList(),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _restController,
                keyboardType: TextInputType.number,
                textInputAction: TextInputAction.done,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                onChanged: _onRestTextChanged,
                onFieldSubmitted: (_) => _handleSubmit(),
                style: inputTextStyle,
                decoration: _buildInputDecoration(
                  label: Constants.labelFieldRestSeconds,
                  hint: Constants.defaultRestSeconds.toString(),
                  isDark: isDark,
                  prefixIcon: Icons.timer_outlined,
                ),
                validator: (String? value) {
                  final int? parsed = int.tryParse(value?.trim() ?? '');
                  if (parsed == null || parsed < 0) {
                    return Constants.labelFieldRestError;
                  }
                  return null;
                },
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.of(context).pop(),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: isDark
                            ? AppColors.textPrimaryDark
                            : AppColors.textPrimary,
                        side: BorderSide(color: borderColor),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      child: Text(
                        Constants.labelCancel,
                        style: isDark
                            ? TextStyles.bodyMediumDark
                            : TextStyles.bodyMedium,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 2,
                    child: ElevatedButton.icon(
                      onPressed: _handleSubmit,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: isDark
                            ? AppColors.accentPill
                            : AppColors.slateNavy,
                        foregroundColor: isDark
                            ? AppColors.textPrimary
                            : AppColors.textOnDark,
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      icon: const Icon(Icons.check_rounded, size: 18),
                      label: Text(
                        Constants.labelAddExercise,
                        style: isDark
                            ? TextStyles.pillLabel
                            : TextStyles.buttonLabelOnDark,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
