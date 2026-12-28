import 'package:macrolab/core/database/app_database.dart';

/// Thrown when an imported backup JSON does not match the MacroLab schema.
class BackupFormatException implements Exception {
  const BackupFormatException(this.message);

  final String message;

  @override
  String toString() => 'BackupFormatException: $message';
}

/// Summary of an incremental merge operation (`BackupService.mergeFromJson`),
/// reporting newly added records and conflicts resolved in favor of the newest
/// `updatedAt` timestamp.
class SyncMergeReport {
  const SyncMergeReport({
    this.profileUpdated = false,
    this.customFoodsAdded = 0,
    this.dailyLogsAdded = 0,
    this.dailyLogsUpdated = 0,
    this.weightLogsAdded = 0,
    this.weightLogsUpdated = 0,
    this.waterLogsAdded = 0,
    this.recipesAdded = 0,
    this.measurementsAdded = 0,
    this.supplementsAdded = 0,
    this.workoutsAdded = 0,
    this.mealGoalsUpdated = 0,
    this.biomarkersAdded = 0,
    this.biomarkersUpdated = 0,
    this.conflictsResolvedByNewer = 0,
  });

  final bool profileUpdated;
  final int customFoodsAdded;
  final int dailyLogsAdded;
  final int dailyLogsUpdated;
  final int weightLogsAdded;
  final int weightLogsUpdated;
  final int waterLogsAdded;
  final int recipesAdded;
  final int measurementsAdded;
  final int supplementsAdded;
  final int workoutsAdded;
  final int mealGoalsUpdated;
  final int biomarkersAdded;
  final int biomarkersUpdated;
  final int conflictsResolvedByNewer;

  int get totalChanges =>
      (profileUpdated ? 1 : 0) +
      customFoodsAdded +
      dailyLogsAdded +
      dailyLogsUpdated +
      weightLogsAdded +
      weightLogsUpdated +
      waterLogsAdded +
      recipesAdded +
      measurementsAdded +
      supplementsAdded +
      workoutsAdded +
      mealGoalsUpdated +
      biomarkersAdded +
      biomarkersUpdated;
}

/// Outcome of a one-tap bidirectional local file synchronization
/// (e.g. ThinkPad ↔ Redmi via Syncthing or a shared local folder).
class LocalFileSyncResult {
  const LocalFileSyncResult({
    required this.filePath,
    required this.mergeReport,
    required this.syncedAt,
    required this.mergedRemoteFile,
  });

  final String filePath;
  final SyncMergeReport mergeReport;
  final DateTime syncedAt;
  final bool mergedRemoteFile;
}

/// Validated custom food entry extracted from a JSON backup.
class ParsedCustomFood {
  const ParsedCustomFood({
    required this.originalId,
    required this.food,
    required this.units,
  });

  final int? originalId;
  final FoodsCompanion food;
  final List<FoodUnitsCompanion> units;
}

/// Validated daily log entry extracted from a JSON backup.
class ParsedDailyLog {
  const ParsedDailyLog({
    this.originalId,
    this.updatedAt,
    required this.foodId,
    required this.foodNameEn,
    required this.foodIsCustom,
    required this.companion,
  });

  final int? originalId;
  final DateTime? updatedAt;
  final int? foodId;
  final String? foodNameEn;
  final bool foodIsCustom;
  final DailyLogsCompanion companion;
}

/// Validated weight log entry extracted from a JSON backup.
class ParsedWeightLog {
  const ParsedWeightLog({
    this.originalId,
    this.updatedAt,
    required this.companion,
  });

  final int? originalId;
  final DateTime? updatedAt;
  final WeightLogsCompanion companion;
}

/// Validated clinical biomarker entry extracted from a JSON backup.
class ParsedBiomarker {
  const ParsedBiomarker({
    this.originalId,
    this.updatedAt,
    required this.companion,
  });

  final int? originalId;
  final DateTime? updatedAt;
  final BiomarkersCompanion companion;
}

/// Validated recipe ingredient extracted from a JSON backup.
class ParsedRecipeItem {
  const ParsedRecipeItem({
    required this.foodId,
    required this.foodNameEn,
    required this.foodIsCustom,
    required this.companion,
  });

  final int foodId;
  final String? foodNameEn;
  final bool foodIsCustom;
  final RecipeItemsCompanion companion;
}

/// Validated recipe with its ingredient companions extracted from a JSON backup.
class ParsedRecipe {
  const ParsedRecipe({
    required this.recipe,
    required this.items,
  });

  final RecipesCompanion recipe;
  final List<ParsedRecipeItem> items;
}

/// Validated supplement definition and its logged ISO dates.
class ParsedSupplement {
  const ParsedSupplement({
    required this.supplement,
    required this.logDates,
  });

  final SupplementsCompanion supplement;
  final List<String> logDates;
}

/// Complete validated payload ready for atomic restore or incremental merge.
class ParsedBackup {
  const ParsedBackup({
    required this.profile,
    required this.customFoods,
    required this.dailyLogs,
    required this.weightLogs,
    this.parsedWeightLogs = const <ParsedWeightLog>[],
    this.waterLogs = const <WaterLogsCompanion>[],
    this.mealGoals = const <MealGoalsCompanion>[],
    this.workoutLogs = const <WorkoutLogsCompanion>[],
    this.recipes = const <ParsedRecipe>[],
    this.bodyMeasurements = const <BodyMeasurementsCompanion>[],
    this.supplements = const <ParsedSupplement>[],
    this.biomarkers = const <BiomarkersCompanion>[],
    this.parsedBiomarkers = const <ParsedBiomarker>[],
  });

  final UserProfilesCompanion? profile;
  final List<ParsedCustomFood> customFoods;
  final List<ParsedDailyLog> dailyLogs;
  final List<WeightLogsCompanion> weightLogs;
  final List<ParsedWeightLog> parsedWeightLogs;
  final List<WaterLogsCompanion> waterLogs;
  final List<MealGoalsCompanion> mealGoals;
  final List<WorkoutLogsCompanion> workoutLogs;
  final List<ParsedRecipe> recipes;
  final List<BodyMeasurementsCompanion> bodyMeasurements;
  final List<ParsedSupplement> supplements;
  final List<BiomarkersCompanion> biomarkers;
  final List<ParsedBiomarker> parsedBiomarkers;
}
