import 'models.dart';

/// Repository mock — data contoh bersama design/flow.md §6–§7.
class AppRepository {
  final List<PantryItem> pantry = [
    const PantryItem(name: 'Tomat', amount: 3, unit: 'buah', status: 'Segera · 2 hari'),
    const PantryItem(name: 'Bayam', amount: 1, unit: 'iket', status: 'Segera · 3 hari'),
    const PantryItem(name: 'Ayam', amount: 2, unit: 'potong', status: 'Segera · 1 hari'),
    const PantryItem(name: 'Telur', amount: 6, unit: 'butir', status: 'Aman'),
    const PantryItem(name: 'Madu', amount: 0, unit: 'g', status: 'Habis'),
    const PantryItem(
      name: 'Saus sambal botolan',
      amount: 0,
      unit: 'botol',
      status: 'Habis',
      personal: true,
    ),
  ];

  final List<Recipe> recipes = [
    Recipe(
      name: 'Telur Dadar Sayur',
      available: 5,
      total: 5,
      missing: '',
      servings: 2,
      ingredients: const [
        RecipeIngredient('Telur', '2 butir'),
        RecipeIngredient('Bayam', '½ iket'),
        RecipeIngredient('Wortel', '1 buah'),
        RecipeIngredient('Bawang merah', '2 butir'),
        RecipeIngredient('Garam', '½ sdt'),
      ],
      steps: const [
        'Kocok telur dan garam.',
        'Tambah bayam dan wortel.',
        'Tumis dengan minyak.',
        'Sajikan hangat.',
      ],
    ),
    const Recipe(
      name: 'Tumis Tahu Tomat',
      available: 5,
      total: 5,
      missing: '',
      servings: 2,
      ingredients: [
        RecipeIngredient('Tahu', '3 potong'),
        RecipeIngredient('Tomat', '3 buah'),
        RecipeIngredient('Cabai', '50 g'),
        RecipeIngredient('Bawang merah', '2 butir'),
        RecipeIngredient('Garam', '½ sdt'),
      ],
      steps: ['Potong tahu dan tomat.', 'Tumis bumbu.', 'Masak sampai matang.'],
    ),
    const Recipe(
      name: 'Nasi Goreng Bawang',
      available: 4,
      total: 5,
      missing: 'kecap',
      servings: 2,
      ingredients: [
        RecipeIngredient('Nasi', '100 g'),
        RecipeIngredient('Telur', '1 butir'),
        RecipeIngredient('Bawang merah', '2 butir'),
        RecipeIngredient('Garam', '½ sdt'),
      ],
      steps: ['Tumis bawang.', 'Masukkan nasi dan telur.', 'Bumbui garam.'],
    ),
    const Recipe(
      name: 'Pancake Pisang Madu',
      available: 4,
      total: 6,
      missing: 'madu & susu',
      servings: 3,
      ingredients: [
        RecipeIngredient('Terigu', '100 g'),
        RecipeIngredient('Pisang', '2 buah'),
        RecipeIngredient('Telur', '1 butir'),
        RecipeIngredient('Madu', '2 sdm'),
      ],
      steps: ['Campur terigu dan telur.', 'Tambah pisang.', 'Panggang sampai matang.'],
    ),
  ];

  MealPlan? plan = const MealPlan(
    name: 'Rencana 5 hari',
    dateRange: '22–26 Des 2026',
    daysBuilt: 3,
    totalDays: 5,
    days: [
      MealDay(day: 'Senin 22', menu: 'Telur Dadar Sayur + Tumis Tahu Tomat'),
      MealDay(day: 'Selasa 23', menu: 'Nasi Goreng Bawang'),
      MealDay(day: 'Rabu 24', menu: 'Butuh restock', needsRestock: true),
      MealDay(day: 'Kamis 25', menu: 'Tumis Tahu Tomat'),
      MealDay(day: 'Jumat 26', menu: 'Telur Dadar Sayur'),
    ],
  );

  final List<CookedLog> cookedLogs = [
    CookedLog(id: '1', recipeName: 'Telur Dadar Sayur', date: '22 Des 2026', detail: 'Telur 2 butir, Bayam ½ iket'),
    CookedLog(id: '2', recipeName: 'Tumis Tahu Tomat', date: '22 Des 2026', detail: 'Tahu 1 potong, Tomat 2 buah'),
    CookedLog(id: '3', recipeName: 'Nasi Goreng Bawang', date: '21 Des 2026', detail: 'Telur 1 butir, Nasi 100 g'),
  ];

  UserProfile profile = const UserProfile(name: 'Nadia', email: 'nadia@kos.id');
  ReminderSettings reminder = ReminderSettings(active: true, time: '08.00');

  bool loggedIn = false;
  String toast = '';
  int horizon = 5;
  String activeDay = 'Sen 22';
  int portions = 2;
}
