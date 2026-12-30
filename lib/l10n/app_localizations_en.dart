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
  String get dashboard => 'Today';

  @override
  String get diary => 'Log';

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
  String get snack => 'Snacks';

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

  @override
  String get logWeight => 'Log weight';

  @override
  String get weightHistory => 'Weight history';

  @override
  String get startingWeight => 'Starting';

  @override
  String get currentWeight => 'Current';

  @override
  String get targetWeight => 'Target';

  @override
  String get weightChange => 'Change';

  @override
  String get recalculateTargets => 'Recalculate targets';

  @override
  String get editGoals => 'Edit daily goals';

  @override
  String get language => 'Language';

  @override
  String get systemDefault => 'System';

  @override
  String get english => 'English';

  @override
  String get spanish => 'Español';

  @override
  String get theme => 'Theme';

  @override
  String get lightMode => 'Light';

  @override
  String get darkMode => 'Dark';

  @override
  String get backupAndRestore => 'Backup & Restore';

  @override
  String get exportBackupJson => 'Export JSON backup';

  @override
  String get importBackupJson => 'Import JSON backup';

  @override
  String get backupExportedSuccess => 'Backup exported successfully';

  @override
  String get backupImportedSuccess => 'Backup restored successfully';

  @override
  String get invalidBackupFile => 'Invalid backup file format';

  @override
  String get confirmRestoreTitle => 'Restore backup?';

  @override
  String get confirmRestoreMessage =>
      'This will replace your current profile, custom foods, diary logs, and weight history with the selected backup.';

  @override
  String get kgUnit => 'kg';

  @override
  String get noteOptional => 'Note (optional)';

  @override
  String get noWeightLogsYet => 'Log your weight to see your progress trend.';

  @override
  String get weightTrend => 'Weight trend';

  @override
  String get deleteWeightTitle => 'Delete weight entry?';

  @override
  String get deleteWeightConfirm =>
      'Remove this weight entry from your history?';

  @override
  String get profileAndGoals => 'Profile & Goals';

  @override
  String get appearanceAndLanguage => 'Appearance & Language';

  @override
  String get goalsUpdatedMessage => 'Daily goals updated';

  @override
  String get weightLoggedMessage => 'Weight logged';

  @override
  String get backupSavedPathLabel => 'Saved to:';

  @override
  String get copyPath => 'Copy path';

  @override
  String get pathCopiedMessage => 'Path copied to clipboard';

  @override
  String get selectBackupFile => 'Select backup file';

  @override
  String get backupFilePath => 'Backup file path';

  @override
  String get noBackupsFound =>
      'No backup files found in the default folder. Enter a file path below.';

  @override
  String get restore => 'Restore';

  @override
  String get fileNotFound => 'File not found';

  @override
  String get close => 'Close';

  @override
  String get weightProgressLabel => 'Goal progress';

  @override
  String get recalculateTargetsDesc =>
      'Update biometrics, activity, or goal with Mifflin-St Jeor';

  @override
  String get editGoalsDesc => 'Manually adjust daily calories and macro grams';

  @override
  String get backupSubtitle =>
      'Export or restore your offline data as a portable JSON file';

  @override
  String get bodyRecomposition => 'Recomposition';

  @override
  String get scanBarcode => 'Scan barcode';

  @override
  String get enterBarcodeManually => 'Enter barcode manually';

  @override
  String get productNotFoundOffline =>
      'Product not found. Create it once to save it offline.';

  @override
  String get sodium => 'Sodium';

  @override
  String get sugar => 'Sugar';

  @override
  String get saturatedFat => 'Saturated fat';

  @override
  String get fiber => 'Fiber';

  @override
  String get waterIntake => 'Hydration';

  @override
  String get notifications => 'Reminders & Notifications';

  @override
  String get mealReminders => 'Meal reminders';

  @override
  String get waterReminders => 'Hydration reminders';

  @override
  String get weeklyWeighInReminder => 'Weekly weigh-in';

  @override
  String get barcodeOptional => 'Barcode (optional)';

  @override
  String get barcodeInputHint => 'e.g. 7702177000018';

  @override
  String get searchBarcode => 'Lookup barcode';

  @override
  String get scanningHint => 'Align the product barcode inside the frame';

  @override
  String get desktopScannerFallback =>
      'Camera scanning is available on Android and iOS. Enter a barcode below to search offline or on Open Food Facts.';

  @override
  String get lookingUpBarcode => 'Looking up product...';

  @override
  String get micronutrients => 'Daily micronutrients';

  @override
  String get mgUnit => 'mg';

  @override
  String get mlUnit => 'ml';

  @override
  String get customWaterAmount => 'Custom';

  @override
  String get addWaterMl => 'Add water (ml)';

  @override
  String get sodiumMgOptional => 'Sodium (mg, optional)';

  @override
  String get sugarOptional => 'Sugar (g, optional)';

  @override
  String get saturatedFatOptional => 'Saturated fat (g, optional)';

  @override
  String get notificationsDesc =>
      'Schedule local offline reminders without an internet connection';

  @override
  String get mealRemindersDesc => 'Daily alerts at your chosen meal times';

  @override
  String get waterRemindersDesc =>
      'Periodic alerts throughout the day to stay hydrated';

  @override
  String get weeklyWeighInDesc => 'Weekly alert every Monday morning';

  @override
  String get desktopNotificationsNote =>
      'Scheduled local alerts run on Android and iOS. Your preferences are saved locally.';

  @override
  String get breakfastReminderBody => 'Time to log your breakfast in MacroLab';

  @override
  String get lunchReminderBody => 'Time to log your lunch in MacroLab';

  @override
  String get dinnerReminderBody => 'Time to log your dinner in MacroLab';

  @override
  String get waterReminderBody => 'Remember to drink a glass of water';

  @override
  String get weighInReminderBody =>
      'Log your weekly weight to track your progress';

  @override
  String get waterAddedMessage => 'Water logged';

  @override
  String get searchOnlineCatalog => 'Search online catalog';

  @override
  String get onlineResults => 'Online catalog (Open Food Facts)';

  @override
  String get searchingOnline => 'Searching online catalog...';

  @override
  String get onlineSearchError =>
      'Could not reach the online catalog. Check your internet connection.';

  @override
  String get noOnlineResults => 'No online products found for this search';

  @override
  String get importAndLog => 'Save & log';

  @override
  String get usdaApiKeyLabel => 'USDA API key (optional)';

  @override
  String get usdaApiKeyHint => 'Uses DEMO_KEY by default';

  @override
  String get usdaApiKeySaved => 'USDA API key updated';

  @override
  String get previousWeek => 'Previous week';

  @override
  String get nextWeek => 'Next week';

  @override
  String get weekdayMon => 'M';

  @override
  String get weekdayTue => 'T';

  @override
  String get weekdayWed => 'W';

  @override
  String get weekdayThu => 'T';

  @override
  String get weekdayFri => 'F';

  @override
  String get weekdaySat => 'S';

  @override
  String get weekdaySun => 'S';

  @override
  String get tabRecent => 'Recent';

  @override
  String get tabFrequent => 'Frequent';

  @override
  String get tabMyFoods => 'My Foods';

  @override
  String get tabMyMeals => 'My Meals';

  @override
  String get createRecipe => 'Create meal';

  @override
  String get editRecipe => 'Edit meal';

  @override
  String get recipeName => 'Meal / recipe name';

  @override
  String get recipeNameHint => 'e.g. High-protein breakfast';

  @override
  String get servingsCount => 'Servings yield';

  @override
  String get perServingPreview => 'Macros per serving';

  @override
  String get ingredients => 'Ingredients';

  @override
  String get addIngredient => 'Add ingredient';

  @override
  String get noIngredientsYet =>
      'Add ingredients from your offline catalog to calculate live macros.';

  @override
  String get validationAtLeastOneIngredient =>
      'Add at least one ingredient before saving';

  @override
  String get noCustomFoodsYet => 'You haven\'t created any custom foods yet.';

  @override
  String get noRecipesYet =>
      'Save your favorite meal combos to log them in one tap.';

  @override
  String get undo => 'Undo';

  @override
  String get quickAddTooltip => 'Quick add 1 serving';

  @override
  String get quickAddedMessage => 'Added to diary';

  @override
  String get recipeLoggedMessage => 'Meal logged to diary';

  @override
  String get recipeSavedMessage => 'Meal saved';

  @override
  String get deleteRecipeTitle => 'Delete meal?';

  @override
  String get deleteRecipeConfirm => 'Remove this saved meal from My Meals?';

  @override
  String get servingsToLog => 'Servings to log';

  @override
  String get logMeal => 'Log meal';

  @override
  String get servingsShort => 'servings';

  @override
  String ingredientsCountLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ingredients',
      one: '1 ingredient',
    );
    return '$_temp0';
  }

  @override
  String get smartPlanTitle => 'Smart Meal Plan';

  @override
  String get generateDayPlan => 'Generate Day Plan';

  @override
  String get generateDayPlanDesc =>
      'Build an optimized offline 4-meal plan matching your daily macros';

  @override
  String get regeneratePlan => 'Regenerate plan';

  @override
  String get applyPlanToDay => 'Apply plan to today';

  @override
  String get planAppliedMessage => 'Meal plan applied to your diary';

  @override
  String get planSummaryTitle => 'Planned vs Daily Goal';

  @override
  String get lockFood => 'Lock food';

  @override
  String get unlockFood => 'Unlock food';

  @override
  String get swapFood => 'Swap food';

  @override
  String get smartPlanNoProfile =>
      'Complete your profile first to generate a meal plan.';

  @override
  String get categoryCarb => 'Carbohydrates';

  @override
  String get categoryVeggieFruit => 'Vegetables & Fruits';

  @override
  String get categoryDairyOther => 'Dairy & Other';

  @override
  String get categoryCompleteMeals => 'Complete Meals';

  @override
  String get quickAddMacros => 'Quick Add macros';

  @override
  String get quickAddSubtitle =>
      'Log calories and macros directly without creating a catalog item';

  @override
  String get quickAddTitleOptional => 'Description (optional)';

  @override
  String get quickAddTitleHint => 'e.g. Restaurant lunch';

  @override
  String get quickAddDefaultTitle => 'Quick Add';

  @override
  String get quickAddCaloriesAutoHint =>
      'Leave empty to auto-calculate (P×4 + C×4 + F×9)';

  @override
  String get quickAddAutoCaloriesPreview => 'Auto-calculated from macros';

  @override
  String get quickAddValidationNeedValue =>
      'Enter calories or at least one macronutrient greater than 0';

  @override
  String get quickAddAddedMessage => 'Quick macros logged';

  @override
  String get mealOptions => 'Meal options';

  @override
  String get dayOptions => 'Day options';

  @override
  String get copyFromYesterday => 'Copy from yesterday';

  @override
  String get copyFromAnotherDate => 'Copy from another date...';

  @override
  String get copyFullDayFromYesterday => 'Copy full day from yesterday';

  @override
  String get copyFullDayFromDate => 'Copy full day from another date...';

  @override
  String entriesCopiedMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count entries copied',
      one: '1 entry copied',
    );
    return '$_temp0';
  }

  @override
  String get noEntriesToCopy => 'No food entries found on that date to copy';

  @override
  String get preparationState => 'Preparation state';

  @override
  String get rawState => 'Raw';

  @override
  String get cookedState => 'Cooked';

  @override
  String get nutritionalEquivalent => 'Nutritional equivalent';

  @override
  String get scanNutritionLabel => 'Scan nutrition label (OCR)';

  @override
  String get scanFromCamera => 'Take photo';

  @override
  String get scanFromGallery => 'Choose from gallery';

  @override
  String get ocrScanning => 'Reading nutrition label...';

  @override
  String get ocrDesktopUnsupported =>
      'Offline OCR scanning is available on Android and iOS. Enter the nutrition values manually below.';

  @override
  String get ocrNoValuesFound =>
      'Could not detect nutrition values. Try a clearer photo or enter them manually.';

  @override
  String get ocrFieldsAutofilled => 'Nutrition fields autofilled from label';

  @override
  String get generateShoppingList => 'Generate shopping list';

  @override
  String get shoppingListTitle => 'Shopping List';

  @override
  String get shoppingListDaysLabel => 'Days to shop for';

  @override
  String daysCountLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days',
      one: '1 day',
    );
    return '$_temp0';
  }

  @override
  String get copyShoppingList => 'Copy list';

  @override
  String get shoppingListCopied => 'Shopping list copied to clipboard';

  @override
  String itemsRemainingLabel(int remaining, int total) {
    return '$remaining of $total items remaining';
  }

  @override
  String get shoppingListAllChecked => 'All ingredients checked off!';

  @override
  String get calorieCycling => 'Calorie & Carb Cycling';

  @override
  String get calorieCyclingDesc =>
      'Boost calories and carbs automatically on training days';

  @override
  String get trainingDays => 'Training days';

  @override
  String get trainingDayBadge => 'Training day';

  @override
  String get restDayBadge => 'Rest day';

  @override
  String get trainingCalorieBonusLabel => 'Training day calorie bonus (kcal)';

  @override
  String get trainingCarbBonusLabel => 'Training day extra carbs (g)';

  @override
  String get cyclingSavedMessage => 'Cycling settings updated';

  @override
  String adaptiveAdjustmentActive(String delta) {
    return 'Active adaptive adjustment: $delta kcal';
  }

  @override
  String get resetAdaptiveAdjustment => 'Reset';

  @override
  String get supplementsTitle => 'Daily Supplements';

  @override
  String get addSupplement => 'Add supplement';

  @override
  String get supplementName => 'Supplement name';

  @override
  String get supplementNameHint => 'e.g. Creatine monohydrate';

  @override
  String get supplementDose => 'Dose';

  @override
  String get supplementDoseHint => 'e.g. 5 g';

  @override
  String get noSupplementsYet =>
      'Track daily creatine, whey, or vitamins in one tap.';

  @override
  String get deleteSupplementTitle => 'Delete supplement?';

  @override
  String get deleteSupplementConfirm =>
      'Remove this supplement and its daily check-off history?';

  @override
  String get bodyMeasurements => 'Body Measurements';

  @override
  String get logMeasurement => 'Log measurement';

  @override
  String get waistCm => 'Waist (cm)';

  @override
  String get neckCm => 'Neck (cm)';

  @override
  String get hipCm => 'Hip (cm)';

  @override
  String get estimatedBodyFat => 'Est. Body Fat';

  @override
  String get leanBodyMass => 'Lean Mass';

  @override
  String get noMeasurementsYet =>
      'Log waist and neck measurements to estimate body fat % (U.S. Navy formula).';

  @override
  String get measurementSavedMessage => 'Body measurement saved';

  @override
  String get deleteMeasurementTitle => 'Delete measurement?';

  @override
  String get deleteMeasurementConfirm =>
      'Remove this body measurement from your history?';

  @override
  String get adaptiveCoachingTitle => 'Weekly Adaptive Coach';

  @override
  String acceptAdjustment(String delta) {
    return 'Apply $delta kcal';
  }

  @override
  String get dismissAdjustment => 'Dismiss';

  @override
  String get coachingAppliedMessage => 'Daily calorie target adjusted';

  @override
  String coachingAdherenceSummary(int pct, String trend) {
    return '14-day adherence: $pct% · Trend: $trend kg/wk';
  }

  @override
  String get coachingReasonLoseTooSlow =>
      'Your weight trend is slower than expected for fat loss. A modest reduction helps restore steady progress.';

  @override
  String get coachingReasonLoseTooFast =>
      'You are losing weight faster than recommended. Adding calories protects lean muscle mass.';

  @override
  String get coachingReasonRecompGaining =>
      'Weight is trending up during recomposition. Trimming a few calories keeps fat gain in check.';

  @override
  String get coachingReasonRecompLosingTooFast =>
      'Weight is dropping faster than ideal for recomposition. Slightly higher calories support muscle retention.';

  @override
  String get coachingReasonGainTooSlow =>
      'Weight gain is below target pace. A small calorie bump supports lean muscle growth.';

  @override
  String get coachingReasonGainTooFast =>
      'Weight is increasing faster than planned. Dialing calories back slightly minimizes excess fat gain.';

  @override
  String get coachingReasonMaintainUp =>
      'Weight is drifting upward from maintenance. A light reduction helps stabilize your weight.';

  @override
  String get coachingReasonMaintainDown =>
      'Weight is drifting downward from maintenance. A small increase helps keep your weight steady.';

  @override
  String get intermittentFasting => 'Intermittent Fasting';

  @override
  String get intermittentFastingDesc =>
      'Track your daily fasting and eating windows offline';

  @override
  String get fastingOff => 'Off';

  @override
  String get startFast => 'Start fast';

  @override
  String get breakFast => 'Break fast';

  @override
  String get fastingElapsed => 'Elapsed';

  @override
  String get fastingRemaining => 'Remaining';

  @override
  String get fastingWindowOpen => 'Eating window open!';

  @override
  String fastingReadyPrompt(String protocol) {
    return 'Tap Start fast after your last meal to begin tracking your $protocol window.';
  }

  @override
  String get adherenceAnalyticsTitle => 'Nutrition Analytics';

  @override
  String get currentStreakLabel => 'Current streak';

  @override
  String get window7Days => '7 days';

  @override
  String get window30Days => '30 days';

  @override
  String get dailyAverages => 'Daily averages vs goal';

  @override
  String loggedDaysLabel(int logged, int total) {
    return '$logged of $total days logged';
  }

  @override
  String get topFoodsTitle => 'Top 5 most logged foods';

  @override
  String get topCalorieSourcesTitle => 'Top 3 calorie sources';

  @override
  String get topSodiumSourcesTitle => 'Top 3 sodium sources';

  @override
  String get noAnalyticsDataYet =>
      'Log a few days of meals to unlock your 7 and 30 day analytics.';

  @override
  String timesLoggedLabel(int count) {
    return '$count×';
  }

  @override
  String get nutritionQualityTitle => 'Nutrition Quality Index';

  @override
  String get qualityExcellent => 'Excellent';

  @override
  String get qualityGood => 'Good';

  @override
  String get qualityFair => 'Fair';

  @override
  String get qualityNeedsAttention => 'Needs attention';

  @override
  String get proteinDensityLabel => 'Protein density';

  @override
  String get sodiumAndSugarLabel => 'Sodium & Sugar';

  @override
  String get goalProjectionTitle => 'Goal Date Projection';

  @override
  String get estimatedGoalDateLabel => 'Estimated target date';

  @override
  String get weeklyRateLabel => 'Projected pace';

  @override
  String get whatIfSimulationLabel => 'What-if calorie adjustment';

  @override
  String get projectionNeedMoreData =>
      'Log at least 2 weigh-ins across different days to project your goal date.';

  @override
  String get projectionGoalReached => 'Target weight reached!';

  @override
  String get projectionMovingAway =>
      'Current trend is moving away from your target. Try simulating a calorie adjustment below.';

  @override
  String get patternInsightsTitle => 'Findings & Patterns (30d)';

  @override
  String get noPatternsDetectedYet =>
      'Keep logging daily meals and weigh-ins to uncover personalized local correlations.';

  @override
  String patternHighSodiumInsight(String delta, int count) {
    return 'Days above your sodium limit correlate with +$delta kg higher next-day scale weight ($count days observed).';
  }

  @override
  String patternLateDinnerInsight(String delta, int count) {
    return 'Late dinners (after 9 PM) correlate with +$delta kg next-day weight fluctuation ($count days observed).';
  }

  @override
  String patternHighProteinAdherence(int pct, int count) {
    return 'Hitting your protein target is linked to +$pct% better daily calorie adherence ($count days observed).';
  }

  @override
  String get totalCookedWeightOptional =>
      'Final cooked batch weight (g, optional)';

  @override
  String get totalCookedWeightHint => 'e.g. 950 g after cooking';

  @override
  String get logByServings => 'By servings';

  @override
  String get logByCookedGrams => 'By cooked grams';

  @override
  String get servedCookedGrams => 'Served cooked weight (g)';

  @override
  String get whatCanIEatTitle => 'What can I eat?';

  @override
  String get whatCanIEatSubtitle =>
      'Fit remaining macros without exceeding calories';

  @override
  String remainingMacrosBanner(int kcal, int p, int c, int f) {
    return 'Remaining: $kcal kcal · P ${p}g · C ${c}g · F ${f}g';
  }

  @override
  String fitScoreBadge(int score) {
    return '$score% fit';
  }

  @override
  String get noMacroGapSuggestions =>
      'Your daily calories are already filled or no matching foods were found.';

  @override
  String get voiceLogTitle => 'Voice Meal Logging';

  @override
  String get voiceLogHint =>
      'Say or type e.g. \"2 eggs, 1 arepa and 150 grams of chicken\"';

  @override
  String get voiceListening => 'Listening...';

  @override
  String get voiceTapToSpeak => 'Tap mic to speak';

  @override
  String get voiceStopListening => 'Stop';

  @override
  String get voiceDesktopFallback =>
      'Microphone speech capture requires Android or iOS. Type a meal phrase below to parse it offline.';

  @override
  String get parsePhrase => 'Parse foods';

  @override
  String get voiceNoMatchesFound =>
      'Could not match any catalog foods from that phrase.';

  @override
  String logAllMatchedFoods(int count) {
    return 'Log $count items';
  }

  @override
  String get ecosystemAndPrivacy => 'Android Ecosystem & Privacy';

  @override
  String get healthConnectSync => 'Health Connect sync';

  @override
  String get healthConnectDesc =>
      'Read daily steps and active calories, and sync weight, hydration, and macros on Android';

  @override
  String get healthConnectDesktopNote =>
      'Health Connect is available on Android devices.';

  @override
  String get dailyActivityTitle => 'Daily Activity (Health Connect)';

  @override
  String get stepsLabel => 'Steps';

  @override
  String get activeCaloriesLabel => 'Active kcal';

  @override
  String get biometricLock => 'Fingerprint / Biometric lock';

  @override
  String get biometricLockDesc =>
      'Require biometric authentication when opening MacroLab';

  @override
  String get biometricPromptReason => 'Authenticate to unlock MacroLab';

  @override
  String get biometricLockedTitle => 'MacroLab is locked';

  @override
  String get biometricUnlockButton => 'Unlock with biometrics';

  @override
  String get biometricUnavailable =>
      'Biometric authentication is not available on this device.';

  @override
  String get exportPdfReport => 'Export PDF Report';

  @override
  String get pdfReportSavedMessage => 'PDF report saved';

  @override
  String get pdfReportError => 'Could not generate the PDF report';

  @override
  String get targetWeightProjectionTitle => 'Target Weight Projection';

  @override
  String weeksRemainingLabel(String weeks) {
    return '$weeks weeks remaining';
  }

  @override
  String get kgPerWeekUnit => 'kg/wk';

  @override
  String get projectedCurveLegend => 'Projected';

  @override
  String get viewFullNutritionFacts => 'View full nutrition facts';

  @override
  String get nutritionFactsTitle => 'Nutrition Facts';

  @override
  String amountPerPortion(String grams) {
    return 'Amount per $grams g';
  }

  @override
  String get dailyValueHeader => '% Daily Value*';

  @override
  String get dailyValueFootnote =>
      '* Based on a 2,000 kcal reference daily diet.';

  @override
  String get totalFat => 'Total Fat';

  @override
  String get transFat => 'Trans Fat';

  @override
  String get cholesterol => 'Cholesterol';

  @override
  String get totalCarbohydrate => 'Total Carbohydrate';

  @override
  String get addedSugars => 'Added Sugars';

  @override
  String get vitaminD => 'Vitamin D';

  @override
  String get calcium => 'Calcium';

  @override
  String get iron => 'Iron';

  @override
  String get potassium => 'Potassium';

  @override
  String get mcgUnit => 'mcg';

  @override
  String get nutritionLabelDetailsOptional =>
      'Detailed Nutrition Facts (optional)';

  @override
  String get transFatOptional => 'Trans fat (g, optional)';

  @override
  String get cholesterolMgOptional => 'Cholesterol (mg, optional)';

  @override
  String get addedSugarOptional => 'Added sugars (g, optional)';

  @override
  String get vitaminDMcgOptional => 'Vitamin D (mcg, optional)';

  @override
  String get calciumMgOptional => 'Calcium (mg, optional)';

  @override
  String get ironMgOptional => 'Iron (mg, optional)';

  @override
  String get potassiumMgOptional => 'Potassium (mg, optional)';

  @override
  String get importFromChefLabTitle => 'Import from ChefLab';

  @override
  String get importFromChefLabHint =>
      'Prefilled from ChefLab. Choose a meal and confirm to log.';

  @override
  String get selectMealLabel => 'Log to meal';

  @override
  String get importFormLabWorkout => 'Import FormLab workout';

  @override
  String get importFormLabDesc =>
      'Import a JSON training summary from clipboard or paste it manually';

  @override
  String get pasteFromClipboard => 'Paste from clipboard';

  @override
  String get formLabJsonInputLabel => 'FormLab JSON';

  @override
  String get formLabImportButton => 'Import workout';

  @override
  String formLabImportedSuccess(int kcal) {
    return 'FormLab workout imported ($kcal kcal)';
  }

  @override
  String get formLabDuplicateWarning =>
      'This workout was already imported for that date';

  @override
  String get formLabInvalidJson =>
      'Invalid FormLab JSON. Check fecha (YYYY-MM-DD) and caloriasEstimadas.';

  @override
  String get formLabEmptyClipboard => 'The clipboard is empty';

  @override
  String get formLabWorkoutSectionTitle => 'FormLab Training';

  @override
  String get workoutBurnLabel => 'Training burn';

  @override
  String get adjustedBudgetLabel => 'Adjusted budget';

  @override
  String readinessBadgeLabel(int score) {
    return 'Readiness $score';
  }

  @override
  String workoutBudgetImpactDeficit(int bonus, int pct, int burned) {
    return '+$bonus kcal added ($pct% of $burned kcal burn) to protect your deficit/recomposition.';
  }

  @override
  String workoutBudgetImpactMaintain(int bonus, int pct, int burned) {
    return '+$bonus kcal added ($pct% of $burned kcal burn) to support daily energy balance.';
  }

  @override
  String workoutBudgetImpactGain(int bonus, int pct, int burned) {
    return '+$bonus kcal added ($pct% of $burned kcal burn) to preserve your muscle-gain surplus.';
  }

  @override
  String get minutesShort => 'min';

  @override
  String get volumeLabel => 'Vol.';

  @override
  String get deleteWorkoutConfirm => 'Remove this imported FormLab workout?';

  @override
  String get sendProfileToFormLab => 'Send profile to FormLab';

  @override
  String get sendProfileToFormLabDesc =>
      'Share weight, height, body fat %, and goal so FormLab adapts exercise recommendations';

  @override
  String get openInFormLab => 'Open in FormLab';

  @override
  String get copyProfileJson => 'Copy JSON';

  @override
  String get formLabProfileSentSuccess => 'Profile sent to FormLab';

  @override
  String get formLabProfileJsonCopied =>
      'FormLab profile JSON copied to clipboard';

  @override
  String get formLabNotInstalledFallback =>
      'Could not open FormLab. Copy the JSON to import it manually.';

  @override
  String lastFormLabSyncLabel(String dateTime) {
    return 'Last sync: $dateTime';
  }

  @override
  String get muscleLevelOptional => 'Training level (optional)';

  @override
  String get muscleLevelUnset => 'Not set';

  @override
  String get muscleLevelBeginner => 'Beginner';

  @override
  String get muscleLevelIntermediate => 'Intermediate';

  @override
  String get muscleLevelAdvanced => 'Advanced';

  @override
  String get profileRequiredForSync =>
      'Complete your profile first to export biometrics to FormLab';

  @override
  String get topContributorsTitle => 'Top Contributors by Nutrient';

  @override
  String get noContributorsForNutrient =>
      'No foods contributed to this nutrient in the selected period.';

  @override
  String totalInPeriodLabel(String amount) {
    return 'Period total: $amount';
  }

  @override
  String get perMealGoals => 'Per-meal goals';

  @override
  String get perMealGoalsDesc =>
      'Optional calorie target and minimum protein per meal';

  @override
  String get perMealGoalsHint =>
      'Leave any field blank to disable the goal for that meal.';

  @override
  String get mealGoalCaloriesLabel => 'Calories (kcal)';

  @override
  String get mealGoalMinProteinLabel => 'Min. protein (g)';

  @override
  String get mealGoalsSavedMessage => 'Per-meal goals updated';

  @override
  String get minProteinShort => 'Min. P';

  @override
  String get carbsDisplayMode => 'Carbohydrates display';

  @override
  String get totalCarbs => 'Total Carbs';

  @override
  String get netCarbs => 'Net Carbs';

  @override
  String get netCarbsDesc =>
      'Calculate carbs as total carbs minus fiber (floored at 0 g)';

  @override
  String get aiGeminiSectionTitle => 'AI / Gemini API Key (Optional)';

  @override
  String get aiGeminiSectionDesc =>
      'Bring Your Own Key (BYOK) to analyze meal photos with Gemini. MacroLab remains 100% offline-first without a key.';

  @override
  String aiApiKeyStatusConfigured(String preview) {
    return 'API key configured ($preview)';
  }

  @override
  String get aiApiKeyStatusNotConfigured =>
      'Not configured (offline-only mode)';

  @override
  String get aiApiKeyFieldLabel => 'Gemini API Key';

  @override
  String get aiApiKeyFieldHint => 'Paste your Gemini API key (AIza...)';

  @override
  String get aiModelLabel => 'Default Gemini model';

  @override
  String get aiModelFallbackHint =>
      'Automatically falls back to an available Gemini model on 404 or 503 errors.';

  @override
  String get aiSaveKey => 'Save key';

  @override
  String get aiValidateKey => 'Validate key';

  @override
  String get aiDeleteKey => 'Delete key';

  @override
  String get aiKeySavedMessage =>
      'Gemini API key saved securely on this device';

  @override
  String get aiKeyDeletedMessage => 'Gemini API key removed';

  @override
  String get aiKeyValidMessage => 'API key is valid and ready';

  @override
  String get aiPrivacyNote =>
      'Stored locally in encrypted device storage. Never included in JSON backups.';

  @override
  String get aiMealPhotoTitle => 'Analyze meal photo (AI)';

  @override
  String get aiMealPhotoSubtitle =>
      'Take a photo or choose from your gallery to estimate foods and macros with your Gemini API key.';

  @override
  String get aiTakePhoto => 'Take photo';

  @override
  String get aiChooseFromGallery => 'Gallery';

  @override
  String get aiCameraUnavailable =>
      'Camera is not available on this device. Choose an image from your gallery instead.';

  @override
  String get aiSetupRequiredTitle => 'Gemini API key required';

  @override
  String get aiSetupRequiredBody =>
      'MacroLab works 100% offline without AI. To analyze meal photos, add your own Gemini API key in Settings.';

  @override
  String get aiGoToSettings => 'Open Settings';

  @override
  String get aiAnalyzingPhoto => 'Analyzing meal photo with Gemini...';

  @override
  String aiDetectedFoodsTitle(int count) {
    return 'Detected foods ($count)';
  }

  @override
  String get aiReviewEditableHint =>
      'Review and adjust grams or macros before saving to your diary.';

  @override
  String aiModelUsedBadge(String model) {
    return 'Model: $model';
  }

  @override
  String aiFallbackUsedBadge(String model) {
    return 'Fallback model: $model';
  }

  @override
  String get aiFoodNameLabel => 'Food name';

  @override
  String get aiEstimatedGramsLabel => 'Grams (g)';

  @override
  String get aiAutoScaleMacros => 'Scale macros with grams';

  @override
  String get aiAddDetectedItem => 'Add item';

  @override
  String get aiRemoveItem => 'Remove item';

  @override
  String aiSaveToDiary(int count) {
    return 'Save $count to diary';
  }

  @override
  String aiSavedToDiaryMessage(int count) {
    return '$count AI-estimated items saved to diary';
  }

  @override
  String get aiRetryAnalysis => 'Retry analysis';

  @override
  String get aiNewPhotoItemDefault => 'Custom food';

  @override
  String get aiErrorMissingKey =>
      'Configure your Gemini API key in Settings first.';

  @override
  String get aiErrorInvalidKey =>
      'Invalid or unauthorized Gemini API key. Check your key in Settings.';

  @override
  String get aiErrorQuotaExceeded =>
      'Gemini API quota exceeded (429). Wait a moment or check your limits.';

  @override
  String get aiErrorServiceUnavailable =>
      'Gemini service is temporarily unavailable (503). Please try again shortly.';

  @override
  String get aiErrorModelNotFound =>
      'Selected Gemini model was not found (404). Try another model in Settings.';

  @override
  String get aiErrorNetwork =>
      'Network error while contacting Gemini. Check your internet connection.';

  @override
  String get aiErrorEmptyResponse =>
      'No foods could be detected in this image. Try a clearer photo or add items manually.';

  @override
  String get aiErrorMalformedResponse =>
      'Gemini returned an unreadable response. Please retry the analysis.';

  @override
  String get vitaminB12 => 'Vitamin B12';

  @override
  String get magnesium => 'Magnesium';

  @override
  String get zinc => 'Zinc';

  @override
  String get omega3 => 'Omega-3';

  @override
  String get vitaminB12McgOptional => 'Vitamin B12 mcg (opt.)';

  @override
  String get magnesiumMgOptional => 'Magnesium mg (opt.)';

  @override
  String get zincMgOptional => 'Zinc mg (opt.)';

  @override
  String get omega3GramsOptional => 'Omega-3 g (opt.)';

  @override
  String get clinicalBiomarkersTitle => 'Clinical Biomarkers';

  @override
  String get clinicalBiomarkersSubtitle =>
      'Track local lab results and compare trends against nutrition & weight.';

  @override
  String get manageBiomarkers => 'Manage & compare';

  @override
  String get addBiomarker => 'Add lab result';

  @override
  String get editBiomarker => 'Edit lab result';

  @override
  String get noBiomarkersYet =>
      'No lab results logged yet. Add fasting glucose, HbA1c, lipids, Vitamin D, or ferritin locally.';

  @override
  String get biomarkerTypeLabel => 'Biomarker preset';

  @override
  String get biomarkerNameLabel => 'Biomarker name';

  @override
  String get biomarkerValueLabel => 'Result value';

  @override
  String get biomarkerUnitLabel => 'Unit';

  @override
  String get biomarkerRefMinLabel => 'Ref. min (opt.)';

  @override
  String get biomarkerRefMaxLabel => 'Ref. max (opt.)';

  @override
  String get biomarkerDateLabel => 'Measured date';

  @override
  String get biomarkerNotesLabel => 'Lab / Notes (optional)';

  @override
  String get biomarkerSavedMessage => 'Lab result saved';

  @override
  String get biomarkerDeletedMessage => 'Lab result deleted';

  @override
  String get deleteBiomarkerTitle => 'Delete lab result?';

  @override
  String get deleteBiomarkerConfirm =>
      'This will remove this biomarker measurement from your local history.';

  @override
  String get biomarkerStatusLow => 'Low';

  @override
  String get biomarkerStatusInRange => 'In range';

  @override
  String get biomarkerStatusHigh => 'High';

  @override
  String get biomarkerStatusUnclassified => 'No ref.';

  @override
  String biomarkerReferenceRangeLabel(String range) {
    return 'Ref: $range';
  }

  @override
  String get biomarkerCrossChartTitle => 'Biomarker vs. Nutrition / Weight';

  @override
  String get biomarkerCrossChartHint =>
      'Both series are scaled to compare trends over the same date window.';

  @override
  String get biomarkerSelectSeriesLabel => 'Biomarker';

  @override
  String get biomarkerCompareMetricLabel => 'Compare with';

  @override
  String biomarkerNoMetricLogsInPeriod(String metric) {
    return 'No $metric logs recorded during this biomarker window yet.';
  }

  @override
  String biomarkerPeriodAvgLabel(String value, String unit) {
    return 'Period avg: $value $unit';
  }

  @override
  String biomarkerLatestValueLabel(String value, String unit) {
    return 'Latest: $value $unit';
  }

  @override
  String get biomarkerPresetFastingGlucose => 'Fasting Glucose';

  @override
  String get biomarkerPresetHba1c => 'HbA1c';

  @override
  String get biomarkerPresetTotalCholesterol => 'Total Cholesterol';

  @override
  String get biomarkerPresetLdl => 'LDL Cholesterol';

  @override
  String get biomarkerPresetHdl => 'HDL Cholesterol';

  @override
  String get biomarkerPresetTriglycerides => 'Triglycerides';

  @override
  String get biomarkerPresetVitaminD => 'Vitamin D (25-OH)';

  @override
  String get biomarkerPresetFerritin => 'Ferritin';

  @override
  String get biomarkerPresetCustom => 'Custom biomarker';

  @override
  String get deviceFileSyncTitle => 'Device File Sync (Desktop ↔ Mobile)';

  @override
  String get deviceFileSyncDesc =>
      'Incrementally merge JSON snapshots with a shared local folder (e.g. Syncthing or Drive). Newer timestamps win automatically without duplicates.';

  @override
  String get syncNowButton => 'Sync now (Merge)';

  @override
  String get mergeJsonFileButton => 'Merge JSON file';

  @override
  String get configureSyncPath => 'Sync file / folder';

  @override
  String get syncPathDialogTitle => 'Local sync folder or JSON path';

  @override
  String get syncPathDialogHint =>
      '/path/to/Syncthing/MacroLab or macrolab_sync.json';

  @override
  String get syncPathDefaultHint => 'Default folder (macrolab_sync.json)';

  @override
  String get syncPathSavedMessage => 'Sync path updated';

  @override
  String lastLocalSyncLabel(String dateTime) {
    return 'Last sync: $dateTime';
  }

  @override
  String syncCompletedSummary(int changes, int conflicts) {
    return 'Sync complete: $changes merged ($conflicts conflicts resolved by newest)';
  }

  @override
  String quickWaterAddedMessage(int ml) {
    return '+$ml ml water added';
  }

  @override
  String get wearOsCompanionNote =>
      'Widget & Wear OS quick actions ready (+250 ml, +500 ml, Quick kcal).';

  @override
  String get deepLinkConfirmTitle => 'Confirm external action';

  @override
  String deepLinkConfirmWaterBody(int ml) {
    return 'An external link requested adding +$ml ml of water to today\'s log. Do you want to save it?';
  }

  @override
  String deepLinkConfirmFormLabBody(
    String type,
    int minutes,
    int kcal,
    String date,
  ) {
    return 'Import FormLab workout ($type, $minutes min, $kcal kcal) for $date?';
  }

  @override
  String get deepLinkConfirmAction => 'Confirm';

  @override
  String deepLinkQuickCaloriesSaved(String title, int kcal) {
    return '$title ($kcal kcal) logged';
  }

  @override
  String get deepLinkActionReverted => 'Action undone';

  @override
  String get shareBackupButton => 'Share backup';

  @override
  String get saveBackupToDeviceButton => 'Save to device (SAF)';

  @override
  String get pickBackupFileButton => 'Browse JSON file...';

  @override
  String get backupSharedSuccess => 'Backup ready to share';

  @override
  String get backupSavedSafSuccess => 'Backup saved safely outside app storage';

  @override
  String get backupCancelledMessage => 'Backup action cancelled';

  @override
  String semanticsCalorieRingRemaining(int consumed, int goal, int remaining) {
    return '$consumed of $goal kcal consumed, $remaining kcal remaining';
  }

  @override
  String semanticsCalorieRingOver(int consumed, int goal, int over) {
    return '$consumed of $goal kcal consumed, $over kcal over goal';
  }

  @override
  String semanticsMacroProgress(
    String macro,
    int consumed,
    int goal,
    int percent,
  ) {
    return '$macro: $consumed of $goal grams, $percent percent';
  }

  @override
  String semanticsSodiumProgress(String label, int consumed, int limit) {
    return '$label: $consumed of $limit milligrams';
  }

  @override
  String semanticsWeightChart(int count, String latestKg, String targetKg) {
    return 'Weight history chart with $count records, latest $latestKg kg, target $targetKg kg';
  }

  @override
  String semanticsGoalProjectionChart(String currentKg, String targetKg) {
    return 'Target weight projection chart from $currentKg kg toward $targetKg kg';
  }

  @override
  String get semanticsShowApiKey => 'Show API key';

  @override
  String get semanticsHideApiKey => 'Hide API key';

  @override
  String semanticsMealAddFood(String meal) {
    return 'Add food to $meal';
  }

  @override
  String semanticsDeleteEntry(String item) {
    return 'Delete $item';
  }

  @override
  String semanticsDayAdherence(int day, int percent) {
    return 'Day $day: $percent percent of calorie goal';
  }

  @override
  String get aiDescribeMealTitle => 'Describe meal (AI)';

  @override
  String get aiModePhotoTab => 'Photo';

  @override
  String get aiModeTextTab => 'Describe';

  @override
  String get aiDescribeMealSubtitle =>
      'Type what you ate in plain language. Gemini estimates each item\'s grams and macros for you to review before saving.';

  @override
  String get aiDescribeMealHint =>
      'e.g. 2 scrambled eggs, 1 cheese arepa, and coffee with milk';

  @override
  String get aiEstimateMealButton => 'Estimate with AI';

  @override
  String get aiAnalyzingText => 'Estimating nutrition with Gemini...';

  @override
  String get aiDescribeMealEmptyError =>
      'Describe at least one food or meal first.';

  @override
  String get foodSourceOfficial => 'Official / Label';

  @override
  String get foodSourceUsda => 'USDA';

  @override
  String get foodSourceOpenFoodFacts => 'Open Food Facts';

  @override
  String get foodSourceUser => 'User';

  @override
  String get foodSourceAiEstimate => 'AI Estimate';

  @override
  String get foodSourceChefLab => 'ChefLab';

  @override
  String foodSourceLabel(String source) {
    return 'Data source: $source';
  }

  @override
  String get chefLabFindRecipeButton => 'Find / suggest recipe in ChefLab';

  @override
  String get chefLabHandoffSubtitle =>
      'Recipes & pantry live in ChefLab — send any recipe back via macrolab://add-food.';

  @override
  String get chefLabNotInstalledMessage =>
      'ChefLab is not installed on this device. Install ChefLab to browse recipes and send nutrition back to MacroLab.';

  @override
  String get adaptiveEnergyTitle => 'Adaptive Energy Expenditure';

  @override
  String get adaptiveEnergyCalibratingTitle =>
      'Calibrating · Insufficient data';

  @override
  String adaptiveEnergyCalibratingBody(
    int loggedDays,
    int requiredDays,
    int loggedWeights,
    int requiredWeights,
  ) {
    return 'Log at least $requiredDays consistent days of intake ($loggedDays/$requiredDays) and $requiredWeights weigh-ins ($loggedWeights/$requiredWeights) over 14+ days so the EWMA trend can filter water fluctuations.';
  }

  @override
  String get adaptiveEnergyEstimatedTdee => 'Estimated TDEE';

  @override
  String get adaptiveEnergyFormulaBaseline => 'Mifflin-St Jeor';

  @override
  String get adaptiveEnergyConfidenceHigh => 'High confidence';

  @override
  String get adaptiveEnergyConfidenceMedium => 'Medium confidence';

  @override
  String get adaptiveEnergyConfidenceLow => 'Low confidence';

  @override
  String get adaptiveEnergyConfidenceCalibrating => 'Calibrating';

  @override
  String adaptiveEnergyMetricsSummary(
    int avgKcal,
    String weeklyDelta,
    int days,
  ) {
    return 'Avg intake $avgKcal kcal/day · EWMA trend $weeklyDelta kg/wk ($days days)';
  }

  @override
  String adaptiveEnergyExplainMatches(String delta) {
    return 'Your observed energy balance closely matches the Mifflin-St Jeor estimate ($delta kcal/day).';
  }

  @override
  String adaptiveEnergyExplainHigher(String delta) {
    return 'Your smoothed weight trend indicates $delta kcal/day higher expenditure than Mifflin-St Jeor (higher NEAT/activity or metabolic output).';
  }

  @override
  String adaptiveEnergyExplainLower(String delta) {
    return 'Your smoothed weight trend indicates $delta kcal/day lower expenditure than Mifflin-St Jeor (metabolic adaptation, lower NEAT, or under-logged portions).';
  }

  @override
  String adaptiveEnergyApplyButton(String delta) {
    return 'Apply suggested adjustment ($delta kcal)';
  }

  @override
  String adaptiveEnergyOnTargetNote(int targetKcal) {
    return 'Your current daily calorie goal ($targetKcal kcal) is already aligned with your observed expenditure.';
  }

  @override
  String get adaptiveEnergyConfirmTitle => 'Apply adaptive calorie target?';

  @override
  String adaptiveEnergyConfirmBody(int currentKcal, int newKcal, String delta) {
    return 'Update your daily target from $currentKcal kcal to $newKcal kcal ($delta kcal/day, capped for safe gradual adjustments) and recalculate daily macros?';
  }

  @override
  String adaptiveEnergyAppliedSuccess(int newKcal) {
    return 'Daily calorie target updated to $newKcal kcal';
  }

  @override
  String get adaptiveEnergyDisclaimer =>
      'Informational estimate based on logged intake and smoothed weight trend (~7,700 kcal/kg). Not medical or clinical advice.';

  @override
  String semanticsAdaptiveEnergyComparison(
    int estimatedKcal,
    int formulaKcal,
    String confidence,
  ) {
    return 'Adaptive expenditure $estimatedKcal kcal per day compared to Mifflin-St Jeor $formulaKcal kcal per day, $confidence';
  }

  @override
  String semanticsAdaptiveEnergyCalibrating(int loggedDays, int requiredDays) {
    return 'Adaptive energy expenditure calibrating: $loggedDays of $requiredDays intake days logged';
  }

  @override
  String get onlineSearchNoConnectionError =>
      'No internet connection detected. Check your network and try again.';

  @override
  String get onlineSearchTimeoutError =>
      'The online catalog took too long to respond. Please try again.';

  @override
  String get onlineSearchRateLimitedError =>
      'Too many requests to the online catalog (HTTP 429). Wait a moment and try again.';

  @override
  String get usdaDemoKeyRateLimitedError =>
      'USDA DEMO_KEY request limit reached (HTTP 429). Wait a moment or set your own free USDA API key in Settings.';

  @override
  String onlineSearchServerError(int code) {
    return 'The online catalog service returned an error (HTTP $code). Try again later.';
  }

  @override
  String get onlineSearchParseError =>
      'Unexpected response format received from the online catalog.';

  @override
  String get moreLoggingMethods => 'Add';

  @override
  String get addMethodsSheetTitle => 'Logging methods';

  @override
  String get editPortionSize => 'Edit portion';

  @override
  String get portionGramsLabel => 'Portion weight (g)';

  @override
  String get portionMultiplierLabel => 'Portion multiplier';

  @override
  String get chefLabFoodFormLabel => 'Form / Preparation';

  @override
  String get chefLabUnitLabel => 'Serving unit';

  @override
  String get chefLabFormRaw => 'Raw';

  @override
  String get chefLabFormCooked => 'Cooked';

  @override
  String get chefLabFormGrilled => 'Grilled';

  @override
  String get chefLabFormBaked => 'Baked';

  @override
  String get chefLabFormFried => 'Fried';

  @override
  String get chefLabFormBoiled => 'Boiled';

  @override
  String get chefLabFormSteamed => 'Steamed';

  @override
  String get foodSourceIcbfOfficial => 'ICBF (Official)';

  @override
  String get foodSourceIcbfEstimated => 'ICBF (Estimated)';

  @override
  String get icbfEstimatedSourceNote =>
      'Estimated values: adjusted from an ICBF TCAC 2018 source erratum (1:3 cooked hydration yield).';

  @override
  String get aboutAndAttributionsTitle => 'About & Data Sources';

  @override
  String get dataSourcesSubtitle =>
      'MacroLab works offline-first using verified public and open nutritional databases.';

  @override
  String get attributionIcbfTitle => 'ICBF TCAC (Colombia)';

  @override
  String get attributionIcbfDesc =>
      'Tabla de Composición de Alimentos Colombianos (ICBF, 2018). Official public food composition reference for Colombia.';

  @override
  String get attributionUsdaTitle => 'USDA FoodData Central (CC0)';

  @override
  String get attributionUsdaDesc =>
      'U.S. Department of Agriculture, Agricultural Research Service. Public domain nutritional data (CC0 1.0).';

  @override
  String get attributionOffTitle => 'Open Food Facts (ODbL)';

  @override
  String get attributionOffDesc =>
      'Open collaborative food products database licensed under the Open Database License (ODbL 1.0).';

  @override
  String lastUsedPortionChip(String portion) {
    return 'Last used: $portion';
  }

  @override
  String get estimatedHouseholdPortions => 'Household portions';

  @override
  String get estimatedBadge => 'Estimated';

  @override
  String semanticsLastUsedPortion(String portion) {
    return 'Apply last used portion: $portion';
  }

  @override
  String semanticsEstimatedPortion(String label, String grams) {
    return 'Estimated household portion: $label, approximately $grams grams';
  }
}
