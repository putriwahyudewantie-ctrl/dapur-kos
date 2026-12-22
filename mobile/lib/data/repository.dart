import 'models.dart';

class AppRepository {
  final List<PantryItem> pantry = [
    const PantryItem(name: 'Tomat', amount: 3, unit: 'buah', status: 'Segera · 2 hari', shelfLifeDays: 7),
    const PantryItem(name: 'Kangkung', amount: 1, unit: 'iket', status: 'Segera · 3 hari', shelfLifeDays: 3),
    const PantryItem(name: 'Ayam', amount: 2, unit: 'potong', status: 'Segera · 1 hari', shelfLifeDays: 2),
    const PantryItem(name: 'Tahu', amount: 3, unit: 'potong', status: 'Segera · 2 hari', shelfLifeDays: 3),
    const PantryItem(name: 'Telur', amount: 6, unit: 'butir', status: 'Aman', shelfLifeDays: 7),
    const PantryItem(name: 'Bawang putih', amount: 5, unit: 'siung', status: 'Aman', shelfLifeDays: 14),
    const PantryItem(name: 'Wortel', amount: 4, unit: 'buah', status: 'Aman', shelfLifeDays: 14),
    const PantryItem(name: 'Madu', amount: 0, unit: 'g', status: 'Habis', shelfLifeDays: 365),
    const PantryItem(
      name: 'Saus sambal botolan',
      amount: 0,
      unit: 'botol',
      status: 'Habis',
      shelfLifeDays: 90,
      personal: true,
    ),
  ];

  final List<Recipe> recipes = [
    const Recipe(
      name: 'Telur Dadar Sayur',
      available: 5,
      total: 5,
      missing: '',
      servings: 2,
      photo: 'assets/images/telur_dadar.png',
      ingredients: [
        RecipeIngredient('Telur', '2 butir'),
        RecipeIngredient('Kangkung', '1 iket'),
        RecipeIngredient('Wortel', '1 buah'),
        RecipeIngredient('Bawang putih', '2 siung'),
        RecipeIngredient('Cabe', '2 buah'),
      ],
      steps: [
        'Kocok telur.',
        'Tambah kangkung, wortel, bawang putih, dan cabe.',
        'Tumis sampai matang.',
        'Sajikan hangat.',
      ],
    ),
    const Recipe(
      name: 'Tumis Tahu Tomat',
      available: 5,
      total: 5,
      missing: '',
      servings: 2,
      photo: 'assets/images/tumis_tahu.png',
      ingredients: [
        RecipeIngredient('Tahu', '3 potong'),
        RecipeIngredient('Tomat', '3 buah'),
        RecipeIngredient('Cabe', '2 buah'),
        RecipeIngredient('Bawang putih', '2 siung'),
        RecipeIngredient('Kangkung', '1 iket'),
      ],
      steps: ['Potong tahu dan tomat.', 'Tumis bawang putih dan cabe.', 'Masak sampai matang.'],
    ),
    const Recipe(
      name: 'Nasi Goreng Bawang',
      available: 4,
      total: 5,
      missing: 'kecap',
      servings: 2,
      photo: 'assets/images/nasi_goreng.png',
      ingredients: [
        RecipeIngredient('Nasi', '100 g'),
        RecipeIngredient('Telur', '1 butir'),
        RecipeIngredient('Bawang putih', '3 siung'),
        RecipeIngredient('Cabe', '2 buah'),
        RecipeIngredient('Kecap', '2 sdm'),
      ],
      steps: ['Tumis bawang putih dan cabe.', 'Masukkan nasi dan telur.', 'Bumbui kecap.'],
    ),
    const Recipe(
      name: 'Pancake Pisang Madu',
      available: 4,
      total: 6,
      missing: 'madu',
      servings: 3,
      photo: 'assets/images/pancake.png',
      ingredients: [
        RecipeIngredient('Terigu', '100 g'),
        RecipeIngredient('Pisang', '2 buah'),
        RecipeIngredient('Telur', '1 butir'),
        RecipeIngredient('Susu', '100 ml'),
        RecipeIngredient('Mentega', '20 g'),
        RecipeIngredient('Madu', '2 sdm'),
      ],
      steps: ['Campur terigu dan susu.', 'Tambah pisang dan telur.', 'Panggang sampai keemasan.'],
    ),
  ];

  final List<Recipe> searchCatalogExtras = [
    const Recipe(
      name: 'Pisang Goreng',
      available: 3,
      total: 4,
      missing: 'minyak',
      servings: 2,
      photo: 'assets/images/pancake.png',
      ingredients: [
        RecipeIngredient('Pisang', '2 buah'),
        RecipeIngredient('Terigu', '50 g'),
        RecipeIngredient('Air', '80 ml'),
        RecipeIngredient('Minyak', '100 ml'),
      ],
      steps: ['Campur terigu dan air.', 'Celupkan pisang.', 'Goreng sampai keemasan.'],
    ),
  ];

  MealPlan? plan = const MealPlan(
    name: 'Rencana 5 hari',
    dateRange: '22–26 Des 2026',
    daysBuilt: 3,
    totalDays: 5,
    days: [
      MealDay(
        day: 'Sen 22',
        menu: 'Telur Dadar Sayur + Tumis Tahu Tomat',
        meals: [
          PlannedMeal(id: 'm1', recipeName: 'Telur Dadar Sayur', portions: 2),
          PlannedMeal(id: 'm2', recipeName: 'Tumis Tahu Tomat', portions: 2),
        ],
      ),
      MealDay(
        day: 'Sel 23',
        menu: 'Nasi Goreng Bawang',
        meals: [
          PlannedMeal(id: 'm3', recipeName: 'Nasi Goreng Bawang', portions: 2),
        ],
      ),
      MealDay(
        day: 'Rab 24',
        menu: 'Telur Dadar Sayur',
        needsRestock: true,
        meals: [
          PlannedMeal(id: 'm4', recipeName: 'Telur Dadar Sayur', portions: 2),
        ],
      ),
      MealDay(
        day: 'Kam 25',
        menu: 'Tumis Tahu Tomat',
        meals: [
          PlannedMeal(id: 'm5', recipeName: 'Tumis Tahu Tomat', portions: 2),
        ],
      ),
      MealDay(
        day: 'Jum 26',
        menu: 'Telur Dadar Sayur',
        meals: [
          PlannedMeal(id: 'm6', recipeName: 'Telur Dadar Sayur', portions: 2),
        ],
      ),
    ],
  );

  final List<CookedLog> cookedLogs = [
    CookedLog(
      id: '1',
      recipeName: 'Telur Dadar Sayur',
      date: '22 Des 2026',
      detail: 'Telur 2 butir, Kangkung ½ iket',
      deltas: const [
        StockDelta(name: 'Telur', amount: 2, unit: 'butir', before: 6, after: 4),
        StockDelta(name: 'Kangkung', amount: 0.5, unit: 'iket', before: 1, after: 0.5),
      ],
    ),
    CookedLog(
      id: '2',
      recipeName: 'Tumis Tahu Tomat',
      date: '22 Des 2026',
      detail: 'Tahu 1 potong, Tomat 2 buah',
      deltas: const [
        StockDelta(name: 'Tahu', amount: 1, unit: 'potong', before: 3, after: 2),
        StockDelta(name: 'Tomat', amount: 2, unit: 'buah', before: 3, after: 1),
      ],
    ),
    CookedLog(
      id: '3',
      recipeName: 'Nasi Goreng Bawang',
      date: '21 Des 2026',
      detail: 'Telur 1 butir, Nasi 100 g',
      deltas: const [
        StockDelta(name: 'Telur', amount: 1, unit: 'butir', before: 7, after: 6),
      ],
    ),
  ];

  List<StockDelta> lastCookDeltas = const [];

  UserProfile profile = const UserProfile(name: 'Nadia', email: 'nadia@kos.id');
  ReminderSettings reminder = ReminderSettings(active: true, time: '08.00');

  bool loggedIn = false;
  String toast = '';
  int horizon = 5;
  String activeDay = 'Sen 22';
  int portions = 2;

  String selectedIngredientName = 'Tomat';
  String selectedRecipeName = 'Telur Dadar Sayur';
  String selectedCookLogId = '1';
  String? selectedMealEntryId;

  final Set<String> favoriteRecipes = {};

  final Map<String, int> globalFavoriteCounts = {
    'Pancake Pisang Madu': 12,
    'Telur Dadar Sayur': 9,
    'Tumis Tahu Tomat': 7,
    'Nasi Goreng Bawang': 4,
    'Pisang Goreng': 3,
  };

  final Set<String> shoppingChecked = {};

  final Set<String> knownEmails = {'nadia@kos.id'};
}
