// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'MacroLab';

  @override
  String get dashboard => 'Dashboard';

  @override
  String get diary => 'Diary';

  @override
  String get progress => 'Progress';

  @override
  String get settings => 'Settings';

  @override
  String get breakfast => 'Breakfast';

  @override
  String get lunch => 'Lunch';

  @override
  String get dinner => 'Dinner';

  @override
  String get snack => 'Snack';

  @override
  String get calories => 'Calories';

  @override
  String get protein => 'Protein';

  @override
  String get carbs => 'Carbs';

  @override
  String get fats => 'Fats';

  @override
  String get remaining => 'Remaining';

  @override
  String get consumed => 'Consumed';

  @override
  String get goal => 'Goal';

  @override
  String get welcomeTitle => 'Welcome to MacroLab';

  @override
  String get welcomeSubtitle =>
      'Track your daily calories and macronutrients completely offline.';

  @override
  String get getStarted => 'Get Started';

  @override
  String get foodSearch => 'Food Search';

  @override
  String get dashboardPlaceholder =>
      'Your daily calorie ring and macro summary will appear here.';

  @override
  String get foodSearchPlaceholder =>
      'Search and log foods completely offline.';

  @override
  String get progressPlaceholder =>
      'Your weight history and progress charts will appear here.';
}
