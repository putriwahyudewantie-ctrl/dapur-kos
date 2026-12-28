import 'package:flutter/material.dart';

import 'screens/auth_screens.dart';
import 'screens/home_screens.dart';
import 'screens/pantry_screens.dart';
import 'screens/planner_screens.dart';
import 'screens/profile_screens.dart';
import 'screens/recipe_screens.dart';

final Map<String, WidgetBuilder> appRoutes = <String, WidgetBuilder>{
  'Splash': (_) => const SplashScreen(),
  'Masuk': (_) => const LoginScreen(),
  'Daftar': (_) => const RegisterScreen(),
  'Masuk — email belum terdaftar': (_) => const LoginEmailNotFoundScreen(),
  'Daftar — email sudah dipakai': (_) => const RegisterEmailTakenScreen(),
  'Lupa kata sandi': (_) => const ForgotPasswordScreen(),
  'Verifikasi email': (_) => const VerifyEmailScreen(),
  'Atur ulang kata sandi': (_) => const ResetPasswordScreen(),
  'Akun & keamanan': (_) => const AccountSecurityScreen(),
  'Perangkat & sesi': (_) => const SessionsScreen(),

  'Beranda': (_) => const BerandaScreen(),
  'Stok': (_) => const StockScreen(),
  'Detail bahan': (_) => const IngredientDetailScreen(),

  'Resep': (_) => const RecipesScreen(),
  'Rekomendasi': (_) => const RecommendationsScreen(),
  'Detail resep': (_) => const RecipeDetailScreen(),
  'Resep favorit': (_) => const FavoriteRecipesScreen(),

  'Rencana': (_) => const PlanScreen(),
  'Buat rencana': (_) => const CreatePlanScreen(),
  'Planner': (_) => const PlannerScreen(),
  'Pratinjau rencana': (_) => const PlanPreviewScreen(),
  'Pratinjau — butuh restock': (_) => const RestockPreviewScreen(),
  'Rencana ditolak': (_) => const PlanRejectedScreen(),
  'Daftar belanja': (_) => const ShoppingListScreen(),
  'Detail rencana': (_) => const PlanDetailScreen(),

  'Profil': (_) => const ProfileScreen(),
  'Tentang normalisasi': (_) => const AboutNormalizationScreen(),
  'Riwayat masak': (_) => const CookHistoryScreen(),
};
