import 'package:flutter/material.dart';
import '../../../app/theme/app_theme.dart';

class StructureScoreCard extends StatelessWidget {
  final int totalScore;

  const StructureScoreCard({
    super.key,
    required this.totalScore,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isDark ? AppTheme.cardDark : AppTheme.cardLight,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: _getScoreColor().withOpacity(0.3),
          width: 1,
        ),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Structure Score',
                style: TextStyle(
                  color: isDark ? AppTheme.textPrimary : AppTheme.textPrimaryLight,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: _getScoreColor().withOpacity(0.15),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  _getScoreLabel(),
                  style: TextStyle(
                    color: _getScoreColor(),
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          // Circular Progress
          SizedBox(
            width: 120,
            height: 120,
            child: Stack(
              alignment: Alignment.center,
              children: [
                SizedBox(
                  width: 120,
                  height: 120,
                  child: CircularProgressIndicator(
                    value: totalScore / 100,
                    strokeWidth: 8,
                    backgroundColor: isDark ? AppTheme.surfaceDark : AppTheme.secondaryLight,
                    valueColor: AlwaysStoppedAnimation<Color>(_getScoreColor()),
                  ),
                ),
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '$totalScore',
                      style: TextStyle(
                        color: _getScoreColor(),
                        fontSize: 36,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      'points',
                      style: TextStyle(
                        color: isDark ? AppTheme.textTertiary : AppTheme.textTertiaryLight,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          // Score Breakdown
          _buildScoreRow('Frequency', totalScore > 20 ? 25 : 10, 25, isDark),
          const SizedBox(height: 8),
          _buildScoreRow('Intensity Stability', totalScore > 45 ? 25 : 15, 25, isDark),
          const SizedBox(height: 8),
          _buildScoreRow('Recovery Match', totalScore > 70 ? 25 : 10, 25, isDark),
          const SizedBox(height: 8),
          _buildScoreRow('Balance', totalScore > 90 ? 25 : 5, 25, isDark),
        ],
      ),
    );
  }

  Widget _buildScoreRow(String label, int score, int maxScore, bool isDark) {
    final percentage = score / maxScore;
    return Row(
      children: [
        Expanded(
          flex: 2,
          child: Text(
            label,
            style: TextStyle(
              color: isDark ? AppTheme.textSecondary : AppTheme.textSecondaryLight,
              fontSize: 12,
            ),
          ),
        ),
        Expanded(
          flex: 3,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: percentage,
              backgroundColor: isDark ? AppTheme.surfaceDark : AppTheme.secondaryLight,
              valueColor: AlwaysStoppedAnimation<Color>(
                percentage > 0.7 ? AppTheme.accent : (isDark ? AppTheme.textTertiary : AppTheme.textTertiaryLight),
              ),
              minHeight: 6,
            ),
          ),
        ),
        const SizedBox(width: 8),
        SizedBox(
          width: 30,
          child: Text(
            '$score/$maxScore',
            style: TextStyle(
              color: isDark ? AppTheme.textTertiary : AppTheme.textTertiaryLight,
              fontSize: 10,
            ),
            textAlign: TextAlign.right,
          ),
        ),
      ],
    );
  }

  Color _getScoreColor() {
    if (totalScore >= 80) return AppTheme.accent; // Green
    if (totalScore >= 60) return const Color(0xFF4ECDC4); // Blue
    if (totalScore >= 40) return const Color(0xFFFFEAA7); // Yellow
    return const Color(0xFFFF6B6B); // Red
  }

  String _getScoreLabel() {
    if (totalScore >= 80) return 'Excellent';
    if (totalScore >= 60) return 'Good';
    if (totalScore >= 40) return 'Fair';
    return 'Needs Work';
  }
}
