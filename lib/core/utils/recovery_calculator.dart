import 'dart:math';
import '../enums/muscle_enum.dart';

/// Recovery Index Calculator
/// 
/// Core algorithm for calculating muscle recovery status
/// Based on: training volume, RPE intensity, sets, and muscle group type
class RecoveryCalculator {
  /// Calculate the recovery percentage for a specific muscle group
  /// 
  /// [lastTrainingDate] - When the muscle was last trained
  /// [volume] - Total training volume (weight × reps × sets)
  /// [averageRPE] - Average RPE (1-10) of the workout
  /// [totalSets] - Total number of sets performed
  /// [muscleGroup] - The muscle group being calculated
  /// 
  /// Returns: Recovery percentage (0-100%)
  static double calculateRecoveryPercentage({
    required DateTime lastTrainingDate,
    required double volume,
    required double averageRPE,
    required int totalSets,
    required MuscleGroup muscleGroup,
  }) {
    if (muscleGroup == MuscleGroup.rest) return 100.0;
    
    final hoursSinceTraining = DateTime.now().difference(lastTrainingDate).inHours;
    
    // Base recovery time varies by muscle group
    final baseRecoveryHours = muscleGroup.baseRecoveryHours.toDouble();
    
    // Intensity multiplier - higher RPE = longer recovery
    final intensityMultiplier = 1.0 + (averageRPE - 5) * 0.1; // 0.5x to 1.5x
    
    // Volume impact - more volume = slightly longer recovery
    final volumeMultiplier = 1.0 + (log(volume + 1) / log(10000)) * 0.3;
    
    // Sets impact
    final setsMultiplier = 1.0 + (totalSets - 10) * 0.02; // Each extra set adds 2% recovery time
    
    // Calculate total required recovery hours
    final requiredRecoveryHours = baseRecoveryHours * intensityMultiplier * volumeMultiplier * setsMultiplier;
    
    // Calculate recovery progress using logarithmic curve
    // Recovery follows a logarithmic pattern - fast at first, then slows
    final recoveryProgress = min(hoursSinceTraining / requiredRecoveryHours, 1.0);
    final recoveryPercentage = _logarithmicRecovery(recoveryProgress) * 100;
    
    return min(recoveryPercentage, 100.0);
  }
  
  /// Logarithmic recovery curve - fast initial recovery, slower at the end
  static double _logarithmicRecovery(double progress) {
    // Using natural log curve: y = ln(1 + 9x) / ln(10)
    // This gives: 0% at x=0, ~50% at x=0.1, ~100% at x=1
    return log(1 + 9 * progress) / log(10);
  }
  
  /// Get recovery status label
  static String getRecoveryStatus(double percentage) {
    if (percentage >= 90) return 'Fully Recovered';
    if (percentage >= 70) return 'Ready to Train';
    if (percentage >= 50) return 'Recovering';
    if (percentage >= 30) return 'Still Fatigued';
    return 'Rest Recommended';
  }
  
  /// Calculate recommended rest days until fully recovered
  static double getRecommendedRestDays({
    required double volume,
    required double averageRPE,
    required int totalSets,
    required MuscleGroup muscleGroup,
  }) {
    if (muscleGroup == MuscleGroup.rest) return 0;
    
    final intensityMultiplier = 1.0 + (averageRPE - 5) * 0.1;
    final volumeMultiplier = 1.0 + (log(volume + 1) / log(10000)) * 0.3;
    final setsMultiplier = 1.0 + (totalSets - 10) * 0.02;
    
    final requiredRecoveryHours = muscleGroup.baseRecoveryHours * 
                                   intensityMultiplier * 
                                   volumeMultiplier * 
                                   setsMultiplier;
    
    return requiredRecoveryHours / 24.0; // Convert hours to days
  }
  
  /// Get training readiness score (0-100)
  /// 
  /// Considers recovery percentage and recent training frequency
  static int getTrainingReadiness({
    required double recoveryPercentage,
    required int daysSinceLastTraining,
    required int consecutiveTrainingDays,
  }) {
    // Base score on recovery
    int score = recoveryPercentage.round();
    
    // Penalty for consecutive training days (overtraining risk)
    if (consecutiveTrainingDays >= 3) {
      score -= (consecutiveTrainingDays - 2) * 10;
    }
    
    // Penalty for training too frequently
    if (daysSinceLastTraining < 2 && recoveryPercentage < 50) {
      score -= 20;
    }
    
    return score.clamp(0, 100);
  }
  
  /// Calculate total weekly volume for a muscle group
  static double calculateWeeklyVolume(List<Map<String, dynamic>> weekWorkouts) {
    double totalVolume = 0;
    for (final workout in weekWorkouts) {
      totalVolume += (workout['volume'] as double?) ?? 0;
    }
    return totalVolume;
  }
  
  /// Get interval recommendation in days
  static double getRecommendedInterval(MuscleGroup muscleGroup) {
    switch (muscleGroup) {
      case MuscleGroup.chest:
      case MuscleGroup.back:
      case MuscleGroup.legs:
        return 4.0; // 4-5 days
      case MuscleGroup.shoulders:
        return 3.0; // 3 days
      case MuscleGroup.arms:
        return 2.0; // 2 days
      case MuscleGroup.rest:
        return 0;
    }
  }
  
  /// Check if training rhythm is optimal
  static bool isRhythmOptimal({
    required double actualInterval,
    required MuscleGroup muscleGroup,
  }) {
    final recommended = getRecommendedInterval(muscleGroup);
    final tolerance = recommended * 0.5; // 50% tolerance
    return (actualInterval - recommended).abs() <= tolerance;
  }
}
