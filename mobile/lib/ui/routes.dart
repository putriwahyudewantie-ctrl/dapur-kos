import 'package:flutter/material.dart';

import 'overlays/pantry_overlays.dart';
import 'overlays/planner_overlays.dart';
import 'overlays/profile_overlays.dart';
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
  'Tautan terkirim': (_) => const ResetLinkSentScreen(),
  'Verifikasi email': (_) => const VerifyEmailScreen(),
  'Atur ulang kata sandi': (_) => const ResetPasswordScreen(),
  'Ubah kata sandi': (_) => const ChangePasswordScreen(),
  'Akun & keamanan': (_) => const AccountSecurityScreen(),
  'Perangkat & sesi': (_) => const SessionsScreen(),

  'Beranda': (_) => const BerandaScreen(),
  'Stok kosong': (_) => const EmptyStockScreen(),
  'Stok': (_) => const StockScreen(),
  'Detail bahan': (_) => const IngredientDetailScreen(),
  'Ubah bahan': (_) => const EditIngredientSheet(),
  'Hapus bahan': (_) => const DeleteIngredientDialog(),
  'Stok tersimpan': (_) => const StockSavedToast(),

  'Resep': (_) => const RecipesScreen(),
  'Rekomendasi': (_) => const RecommendationsScreen(),
  'Detail resep': (_) => const RecipeDetailScreen(),
  'Resep favorit': (_) => const FavoriteRecipesScreen(),

  'Tambah ke rencana': (_) => const AddToPlanSheet(),
  'Rencana': (_) => const PlanScreen(),
  'Rencana kosong': (_) => const EmptyPlanScreen(),
  'Buat rencana': (_) => const CreatePlanScreen(),
  'Planner': (_) => const PlannerScreen(),
  'Pilih resep': (_) => const PickRecipeSheet(),
  'Pratinjau rencana': (_) => const PlanPreviewScreen(),
  'Pratinjau — butuh restock': (_) => const RestockPreviewScreen(),
  'Rencana ditolak': (_) => const PlanRejectedScreen(),
  'Daftar belanja': (_) => const ShoppingListScreen(),
  'Detail rencana': (_) => const PlanDetailScreen(),
  'Ubah rencana': (_) => const EditPlanSheet(),
  'Hapus rencana': (_) => const DeletePlanDialog(),
  'Sudah dimasak': (_) => const MarkCookedDialog(),
  'Stok setelah masak': (_) => const StockAfterCookScreen(),
  'Sudah ditandai': (_) => const AlreadyMarkedDialog(),
  'Batalkan catatan': (_) => const UndoCookDialog(),

  'Profil': (_) => const ProfileScreen(),
  'Ubah profil': (_) => const EditProfileScreen(),
  'Tentang normalisasi': (_) => const AboutNormalizationScreen(),
  'Riwayat masak': (_) => const CookHistoryScreen(),
  'Keluar': (_) => const LogoutDialog(),
};
