import 'package:flutter/material.dart';
import '../../../app/theme/app_theme.dart';
import '../../../core/enums/muscle_enum.dart';

class PlanSelector extends StatelessWidget {
  final String selectedPlan;
  final Function(String) onPlanSelected;
  final VoidCallback onAddCustomPlan;
  final List<String> customPlanNames;

  const PlanSelector({
    super.key,
    required this.selectedPlan,
    required this.onPlanSelected,
    required this.onAddCustomPlan,
    this.customPlanNames = const [],
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final presetPlans = ['PPL', 'Upper/Lower', 'Bro Split'];
    final allPlans = [...presetPlans, ...customPlanNames];

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? AppTheme.cardDark : AppTheme.cardLight,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Select Training Plan',
                style: TextStyle(
                  color: isDark ? AppTheme.textPrimary : AppTheme.textPrimaryLight,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
              GestureDetector(
                onTap: onAddCustomPlan,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: AppTheme.accent.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.add,
                        color: AppTheme.accent,
                        size: 16,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        'Custom',
                        style: TextStyle(
                          color: AppTheme.accent,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: allPlans.map((plan) {
              final isSelected = plan == selectedPlan;
              final isPreset = presetPlans.contains(plan);
              return GestureDetector(
                onTap: () => onPlanSelected(plan),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: BoxDecoration(
                    color: isSelected 
                        ? AppTheme.accent.withOpacity(0.2) 
                        : isDark ? AppTheme.surfaceDark : AppTheme.secondaryLight,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: isSelected 
                          ? AppTheme.accent 
                          : Colors.transparent,
                      width: 1,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        _getPlanIcon(plan),
                        color: isSelected 
                            ? AppTheme.accent 
                            : isDark ? AppTheme.textTertiary : AppTheme.textTertiaryLight,
                        size: 18,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        plan,
                        style: TextStyle(
                          color: isSelected 
                              ? AppTheme.accent 
                              : isDark ? AppTheme.textSecondary : AppTheme.textSecondaryLight,
                          fontSize: 13,
                          fontWeight: isSelected 
                              ? FontWeight.w600 
                              : FontWeight.normal,
                        ),
                      ),
                      if (!isPreset) ...[
                        const SizedBox(width: 4),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                          decoration: BoxDecoration(
                            color: AppTheme.accent.withOpacity(0.3),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            'Custom',
                            style: TextStyle(
                              color: AppTheme.accent,
                              fontSize: 8,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  IconData _getPlanIcon(String plan) {
    switch (plan) {
      case 'PPL':
        return Icons.rotate_right;
      case 'Upper/Lower':
        return Icons.swap_vert;
      case 'Bro Split':
        return Icons.calendar_view_week;
      default:
        return Icons.fitness_center;
    }
  }
}
