// Barrel: semua layar prototype, dikelompokkan per fitur.
export 'screen_spec.dart';
export 'dapur_kos_screen.dart';
export 'screens/auth.dart';
export 'screens/pantry.dart';
export 'screens/recipes.dart';
export 'screens/planner.dart';
export 'screens/profile.dart';
export 'screens/saved.dart';

import 'screen_spec.dart';
import 'screens/auth.dart';
import 'screens/pantry.dart';
import 'screens/recipes.dart';
import 'screens/planner.dart';
import 'screens/profile.dart';
import 'screens/saved.dart';

/// 49 route = 49 frame di design/dapur-kos.figcraft.
final Map<String, ScreenSpec> screens = <String, ScreenSpec>{
  ...authScreens,
  ...pantryScreens,
  ...recipeScreens,
  ...plannerScreens,
  ...profileScreens,
  ...savedScreens,
};
