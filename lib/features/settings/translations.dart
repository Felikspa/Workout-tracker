import 'package:flutter/material.dart';

class AppTranslations {
  static final Map<String, Map<String, String>> _translations = {
    // Combined translations
    'en': {
      // Navigation
      'calendar': 'Calendar',
      'today': 'Today',
      'analysis': 'Analysis',
      'plan': 'Plan',
      'settings': 'Settings',
      // Today Workout Screen
      'todays_training': "Today's Training",
      'ready_to_train': 'Ready to train',
      'start': 'Start',
      'save': 'Save',
      'cancel': 'Cancel',
      'no_workout_scheduled': 'No workout scheduled for today',
      'tap_start_to_begin': 'Tap Start to begin recording',
      'select_muscle_groups': 'Select muscle groups for today:',
      'add_exercise': 'Add Exercise',
      'workout_name': 'Workout Name',
      'enter_workout_name': 'Enter workout name',
      'custom_workout': 'Custom Workout',
      // Exercise
      'weight': 'Weight',
      'reps': 'Reps',
      'rpe': 'RPE',
      'sets': 'Sets',
      // Settings Screen
      'language': 'Language',
      'english': 'English',
      'chinese': '中文',
      'theme': 'Theme',
      'dark_mode': 'Dark Mode',
      'light_mode': 'Light Mode',
      'appearance': 'Appearance',
      'about': 'About',
      'version': 'Version',
    },
    'zh': {
      // Navigation
      'calendar': '日历',
      'today': '今日训练',
      'analysis': '分析',
      'plan': '计划',
      'settings': '设置',
      // Today Workout Screen
      'todays_training': '今日训练',
      'ready_to_train': '准备训练',
      'start': '开始',
      'save': '保存',
      'cancel': '取消',
      'no_workout_scheduled': '今天没有安排训练',
      'tap_start_to_begin': '点击开始记录训练',
      'select_muscle_groups': '选择今天要训练的肌肉群：',
      'add_exercise': '添加动作',
      'workout_name': '训练名称',
      'enter_workout_name': '输入训练名称',
      'custom_workout': '自定义训练',
      // Exercise
      'weight': '重量',
      'reps': '次数',
      'rpe': 'RPE',
      'sets': '组数',
      // Settings Screen
      'language': '语言',
      'english': 'English',
      'chinese': '中文',
      'theme': '主题',
      'dark_mode': '深色模式',
      'light_mode': '浅色模式',
      'appearance': '外观',
      'about': '关于',
      'version': '版本',
    },
  };

  static String translate(BuildContext context, String key) {
    final locale = Localizations.localeOf(context).languageCode;
    return _translations[locale]?[key] ?? _translations['en']?[key] ?? key;
  }

  // Static method to get translation without context
  static String get(String languageCode, String key) {
    return _translations[languageCode]?[key] ?? _translations['en']?[key] ?? key;
  }
}

// Custom localizations delegate
class AppLocalizationsDelegate extends LocalizationsDelegate<AppTranslations> {
  const AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) {
    return ['en', 'zh'].contains(locale.languageCode);
  }

  @override
  Future<AppTranslations> load(Locale locale) async {
    return AppTranslations();
  }

  @override
  bool shouldReload(AppLocalizationsDelegate old) => false;
}

// Helper extension for easy translation
extension TranslateExtension on String {
  String tr(BuildContext context) {
    return AppTranslations.translate(context, this);
  }
}
