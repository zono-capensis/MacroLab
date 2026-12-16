// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get appTitle => 'MacroLab';

  @override
  String get dashboard => 'Resumen';

  @override
  String get diary => 'Diario';

  @override
  String get progress => 'Progreso';

  @override
  String get settings => 'Ajustes';

  @override
  String get breakfast => 'Desayuno';

  @override
  String get lunch => 'Almuerzo';

  @override
  String get dinner => 'Cena';

  @override
  String get snack => 'Merienda';

  @override
  String get calories => 'Calorías';

  @override
  String get protein => 'Proteína';

  @override
  String get carbs => 'Carbohidratos';

  @override
  String get fats => 'Grasas';

  @override
  String get remaining => 'Restantes';

  @override
  String get consumed => 'Consumidas';

  @override
  String get goal => 'Objetivo';

  @override
  String get welcomeTitle => 'Bienvenido a MacroLab';

  @override
  String get welcomeSubtitle =>
      'Registra tus calorías y macronutrientes diarios completamente sin conexión.';

  @override
  String get getStarted => 'Comenzar';

  @override
  String get foodSearch => 'Buscar alimentos';

  @override
  String get dashboardPlaceholder =>
      'Tu anillo diario de calorías y resumen de macros aparecerán aquí.';

  @override
  String get foodSearchPlaceholder =>
      'Busca y registra alimentos completamente sin conexión.';

  @override
  String get progressPlaceholder =>
      'Tu historial de peso y gráficos de progreso aparecerán aquí.';
}
