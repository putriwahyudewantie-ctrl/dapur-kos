import 'models.dart';

/// Repository mock — menggantikan API sampai backend FastAPI tersedia.
/// Semua angka memakai data contoh bersama `design/flow.md` §6–§7.
class AppRepository {
  final List<PantryItem> pantry = [
    const PantryItem(name: 'Tomat', amount: 3, unit: 'buah', status: 'Segera · 2 hari'),
    const PantryItem(name: 'Bayam', amount: 1, unit: 'iket', status: 'Segera · 3 hari'),
    const PantryItem(name: 'Ayam', amount: 2, unit: 'potong', status: 'Segera · 1 hari'),
    const PantryItem(name: 'Telur', amount: 6, unit: 'butir', status: 'Aman'),
    const PantryItem(name: 'Madu', amount: 0, unit: 'g', status: 'Habis'),
    const PantryItem(name: 'Saus sambal botolan', amount: 0, unit: 'botol', status: 'Habis'),
  ];

  final List<Recipe> recipes = [
    Recipe(
      name: 'Telur Dadar Sayur',
      available: 5,
      total: 5,
      missing: '',
      ingredients: const [
        (name: 'Telur', amount: '2 butir'),
        (name: 'Bayam', amount: '½ iket'),
        (name: 'Wortel', amount: '1 buah'),
        (name: 'Bawang merah', amount: '2 butir'),
        (name: 'Garam', amount: '½ sdt'),
      ],
    ),
    const Recipe(
      name: 'Tumis Tahu Tomat',
      available: 5,
      total: 5,
      missing: '',
      ingredients: [
        (name: 'Tahu', amount: '3 potong'),
        (name: 'Tomat', amount: '3 buah'),
        (name: 'Cabai', amount: '50 g'),
        (name: 'Bawang merah', amount: '2 butir'),
        (name: 'Garam', amount: '½ sdt'),
      ],
    ),
    const Recipe(
      name: 'Nasi Goreng Bawang',
      available: 4,
      total: 5,
      missing: 'kecap',
      ingredients: [
        (name: 'Nasi', amount: '100 g'),
        (name: 'Telur', amount: '1 butir'),
        (name: 'Bawang merah', amount: '2 butir'),
        (name: 'Garam', amount: '½ sdt'),
      ],
    ),
    const Recipe(
      name: 'Pancake Pisang Madu',
      available: 4,
      total: 6,
      missing: 'madu & susu',
      ingredients: [
        (name: 'Terigu', amount: '100 g'),
        (name: 'Pisang', amount: '2 buah'),
        (name: 'Telur', amount: '1 butir'),
        (name: 'Madu', amount: '2 sdm'),
      ],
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
    CookedLog(
      id: '1',
      recipeName: 'Telur Dadar Sayur',
      date: '22 Des 2026',
      detail: 'Bayam ½ iket',
    ),
    CookedLog(
      id: '2',
      recipeName: 'Tumis Tahu Tomat',
      date: '22 Des 2026',
      detail: 'Tahu 1 · Tomat 2',
    ),
    CookedLog(
      id: '3',
      recipeName: 'Nasi Goreng Bawang',
      date: '21 Des 2026',
      detail: 'Telur 1 · Nasi 100 g',
    ),
  ];

  UserProfile profile = const UserProfile(name: 'Nadia', email: 'nadia@kos.id');

  ReminderSettings reminder = ReminderSettings(active: true, time: '08.00');

  bool loggedIn = false;
}
