import 'package:flutter/material.dart';
import '../../../app/theme/app_theme.dart';

class PlanSelector extends StatelessWidget {
  final String selectedPlan;
  final Function(String) onPlanSelected;

  const PlanSelector({
    super.key,
    required this.selectedPlan,
    required this.onPlanSelected,
  });

  @override
  Widget build(BuildContext context) {
    final plans = ['PPL', 'Upper/Lower', 'Bro Split'];

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.cardDark,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Select Training Plan',
            style: TextStyle(
              color: AppTheme.textPrimary,
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: plans.map((plan) {
              final isSelected = plan == selectedPlan;
              return Expanded(
                child: GestureDetector(
                  onTap: () => onPlanSelected(plan),
                  child: Container(
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    decoration: BoxDecoration(
                      color: isSelected 
                          ? AppTheme.accent.withOpacity(0.2) 
                          : AppTheme.surfaceDark,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: isSelected 
                            ? AppTheme.accent 
                            : Colors.transparent,
                        width: 1,
                      ),
                    ),
                    child: Column(
                      children: [
                        Icon(
                          _getPlanIcon(plan),
                          color: isSelected 
                              ? AppTheme.accent 
                              : AppTheme.textTertiary,
                          size: 24,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          plan,
                          style: TextStyle(
                            color: isSelected 
                                ? AppTheme.accent 
                                : AppTheme.textSecondary,
                            fontSize: 12,
                            fontWeight: isSelected 
                                ? FontWeight.w600 
                                : FontWeight.normal,
                          ),
                        ),
                      ],
                    ),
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
