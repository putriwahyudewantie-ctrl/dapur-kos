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

/// 50 route = 50 frame di design/dapur-kos.figcraft (49 asli + `Resep favorit`).
final Map<String, ScreenSpec> screens = <String, ScreenSpec>{
  ...authScreens,
  ...pantryScreens,
  ...recipeScreens,
  ...plannerScreens,
  ...profileScreens,
  ...savedScreens,
};
