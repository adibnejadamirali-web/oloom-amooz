import 'package:flutter/material.dart';
import '../l10n/app_localizations.dart';
import 'atom_logo.dart';

class GradePickerDialog extends StatefulWidget {
  const GradePickerDialog({
    super.key,
    required this.initialGrade,
    required this.isDismissible,
  });

  final int initialGrade;
  final bool isDismissible;

  static Future<int?> show(
    BuildContext context, {
    int initialGrade = 7,
    bool isDismissible = true,
  }) {
    return showDialog<int>(
      context: context,
      barrierDismissible: isDismissible,
      builder: (_) => GradePickerDialog(
        initialGrade: initialGrade,
        isDismissible: isDismissible,
      ),
    );
  }

  @override
  State<GradePickerDialog> createState() => _GradePickerDialogState();
}

class _GradePickerDialogState extends State<GradePickerDialog> {
  late int _selected;

  static const _gradeColors = [
    Color(0xFF10B981),
    Color(0xFF06B6D4),
    Color(0xFF3B82F6),
    Color(0xFF6366F1),
    Color(0xFF8B5CF6),
    Color(0xFFEC4899),
    Color(0xFF0EA5A4),
    Color(0xFFF59E0B),
    Color(0xFFEF4444),
  ];

  @override
  void initState() {
    super.initState();
    _selected = widget.initialGrade.clamp(1, 9);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    return PopScope(
      canPop: widget.isDismissible,
      child: Dialog(
        insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
        child: Padding(
          padding: const EdgeInsets.all(22),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const AtomLogo(size: 64),
                const SizedBox(height: 10),
                Text(
                  l10n.t('grade_popup_title'),
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  l10n.t('grade_popup_subtitle'),
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 18),
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    mainAxisSpacing: 10,
                    crossAxisSpacing: 10,
                    childAspectRatio: 1.25,
                  ),
                  itemCount: 9,
                  itemBuilder: (_, idx) {
                    final grade = idx + 1;
                    final selected = _selected == grade;
                    final color = _gradeColors[idx];
                    return InkWell(
                      borderRadius: BorderRadius.circular(16),
                      onTap: () => setState(() => _selected = grade),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 180),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(16),
                          color: selected
                              ? color
                              : color.withValues(alpha: 0.11),
                          border: Border.all(
                            color: selected
                                ? color
                                : color.withValues(alpha: 0.25),
                            width: selected ? 2 : 1,
                          ),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              '$grade',
                              style: theme.textTheme.titleLarge?.copyWith(
                                fontWeight: FontWeight.w900,
                                color: selected ? Colors.white : color,
                              ),
                            ),
                            Text(
                              l10n.gradeLabel(grade),
                              style: theme.textTheme.labelSmall?.copyWith(
                                fontWeight: FontWeight.w700,
                                color: selected
                                    ? Colors.white
                                    : theme.colorScheme.onSurface,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () => Navigator.of(context).pop(_selected),
                    icon: const Icon(Icons.rocket_launch_rounded),
                    label: Text(l10n.t('confirm_grade')),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
