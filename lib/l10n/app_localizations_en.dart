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

  @override
  String get sex => 'Sex';

  @override
  String get male => 'Male';

  @override
  String get female => 'Female';

  @override
  String get age => 'Age';

  @override
  String get heightCm => 'Height (cm)';

  @override
  String get currentWeightKg => 'Current weight (kg)';

  @override
  String get targetWeightKg => 'Target weight (kg)';

  @override
  String get activityLevel => 'Activity level';

  @override
  String get sedentary => 'Sedentary';

  @override
  String get sedentaryDesc => 'Little or no exercise, desk job';

  @override
  String get lightActivity => 'Light activity';

  @override
  String get lightActivityDesc => 'Light exercise 1–3 days per week';

  @override
  String get moderateActivity => 'Moderate activity';

  @override
  String get moderateActivityDesc => 'Moderate exercise 3–5 days per week';

  @override
  String get active => 'Active';

  @override
  String get activeDesc => 'Hard exercise 6–7 days per week';

  @override
  String get veryActive => 'Very active';

  @override
  String get veryActiveDesc => 'Intense daily training or physical job';

  @override
  String get fitnessGoal => 'Your goal';

  @override
  String get loseWeight => 'Lose weight';

  @override
  String get maintainWeight => 'Maintain';

  @override
  String get gainMuscle => 'Gain muscle';

  @override
  String get dailyCalorieTarget => 'Daily calorie target';

  @override
  String get recommendedMacros => 'Recommended macros';

  @override
  String get bmrLabel => 'BMR';

  @override
  String get tdeeLabel => 'TDEE';

  @override
  String get kcalUnit => 'kcal';

  @override
  String get gramsUnit => 'g';

  @override
  String get saveAndContinue => 'Save & Continue';

  @override
  String get previewIncompleteHint =>
      'Enter valid age, height, and weight to preview your daily targets.';

  @override
  String get validationRequired => 'This field is required';

  @override
  String get validationInvalidNumber => 'Enter a valid number';

  @override
  String get validationAgeRange => 'Enter an age between 13 and 100';

  @override
  String get validationHeightRange => 'Enter a height between 100 and 250 cm';

  @override
  String get validationWeightRange => 'Enter a weight between 30 and 300 kg';

  @override
  String get today => 'Today';

  @override
  String get yesterday => 'Yesterday';

  @override
  String get tomorrow => 'Tomorrow';

  @override
  String get kcalRemaining => 'kcal remaining';

  @override
  String get kcalOver => 'kcal over';

  @override
  String get addFood => 'Add food';

  @override
  String get noFoodsLogged => 'No foods logged yet';

  @override
  String get deleteLogTitle => 'Delete entry?';

  @override
  String get deleteLogConfirm => 'Remove this food from your daily diary?';

  @override
  String get cancel => 'Cancel';

  @override
  String get delete => 'Delete';

  @override
  String get editQuantity => 'Edit quantity';

  @override
  String get save => 'Save';

  @override
  String get gramsShort => 'g';

  @override
  String get previousDay => 'Previous day';

  @override
  String get nextDay => 'Next day';

  @override
  String get selectDate => 'Select date';

  @override
  String get quantity => 'Quantity';

  @override
  String get validationPositiveNumber => 'Enter a value greater than 0';

  @override
  String get dashboardError => 'Could not load your daily summary.';

  @override
  String get searchFoodHint => 'Search foods or brand...';

  @override
  String get recentFoods => 'Recent foods';

  @override
  String get allFoods => 'All';

  @override
  String get customFoods => 'Custom';

  @override
  String get createCustomFood => 'Create food';

  @override
  String get foodNameEn => 'Name (English)';

  @override
  String get foodNameEs => 'Name (Spanish)';

  @override
  String get brandOptional => 'Brand (optional)';

  @override
  String get category => 'Category';

  @override
  String get nutritionBasis => 'Nutrition basis';

  @override
  String get per100g => 'Per 100 g';

  @override
  String get perServing => 'Per serving';

  @override
  String get servingSizeGrams => 'Serving size (g)';

  @override
  String get fiberOptional => 'Fiber (g, optional)';

  @override
  String get householdUnitOptional => 'Household unit (optional)';

  @override
  String get unitNameEn => 'Unit name (English)';

  @override
  String get unitNameEs => 'Unit name (Spanish)';

  @override
  String get unitGrams => 'Unit weight (g)';

  @override
  String get unit => 'Unit';

  @override
  String get grams => 'Grams';

  @override
  String get totalWeight => 'Total weight';

  @override
  String get addToMeal => 'Add to meal';

  @override
  String get noResultsFound => 'No foods match your search';

  @override
  String get clearSearch => 'Clear search';

  @override
  String get foodAddedMessage => 'Food added to your diary';

  @override
  String get customFoodCreatedMessage => 'Custom food saved';

  @override
  String get nutritionalValues => 'Nutritional values';

  @override
  String get macroProteinShort => 'P';

  @override
  String get macroCarbsShort => 'C';

  @override
  String get macroFatsShort => 'F';

  @override
  String get validationAtLeastOneName => 'Enter a name in English or Spanish';

  @override
  String get validationNonNegativeNumber => 'Enter 0 or a positive number';

  @override
  String get validationUnitIncomplete =>
      'Complete both a unit name and weight, or leave them empty';

  @override
  String get categoryProtein => 'Protein';

  @override
  String get categoryGrains => 'Grains & Cereals';

  @override
  String get categoryFruits => 'Fruits';

  @override
  String get categoryVegetables => 'Vegetables';

  @override
  String get categoryDairy => 'Dairy';

  @override
  String get categoryFats => 'Healthy Fats & Nuts';

  @override
  String get categoryLegumes => 'Legumes';

  @override
  String get categoryOther => 'Other';
}
