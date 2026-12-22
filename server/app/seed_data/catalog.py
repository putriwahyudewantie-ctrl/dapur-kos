INGREDIENTS = [
    {"name": "Telur", "base_unit": "butir", "shelf_life_days": 7, "aliases": ["telur ayam"]},
    {"name": "Kangkung", "base_unit": "gram", "shelf_life_days": 3, "aliases": ["bayam"]},
    {"name": "Wortel", "base_unit": "buah", "shelf_life_days": 14, "aliases": []},
    {"name": "Bawang putih", "base_unit": "siung", "shelf_life_days": 14, "aliases": ["baput", "bawang"]},
    {"name": "Cabe", "base_unit": "buah", "shelf_life_days": 7, "aliases": ["cabai"]},
    {"name": "Tahu", "base_unit": "potong", "shelf_life_days": 3, "aliases": []},
    {"name": "Tomat", "base_unit": "buah", "shelf_life_days": 7, "aliases": ["tomat merah", "tomato"]},
    {"name": "Nasi", "base_unit": "gram", "shelf_life_days": 2, "aliases": []},
    {"name": "Kecap", "base_unit": "mililiter", "shelf_life_days": 180, "aliases": []},
    {"name": "Terigu", "base_unit": "gram", "shelf_life_days": 90, "aliases": ["tepung terigu"]},
    {"name": "Pisang", "base_unit": "buah", "shelf_life_days": 5, "aliases": []},
    {"name": "Susu", "base_unit": "mililiter", "shelf_life_days": 7, "aliases": []},
    {"name": "Mentega", "base_unit": "gram", "shelf_life_days": 30, "aliases": []},
    {"name": "Madu", "base_unit": "mililiter", "shelf_life_days": 365, "aliases": []},
    {"name": "Ayam", "base_unit": "potong", "shelf_life_days": 2, "aliases": []},
    {"name": "Minyak", "base_unit": "mililiter", "shelf_life_days": 365, "aliases": []},
]

CONVERSIONS = [
    {"ingredient": None, "from_unit": "kilogram", "to_unit": "gram", "factor": "1000"},
    {"ingredient": None, "from_unit": "liter", "to_unit": "mililiter", "factor": "1000"},
    {"ingredient": "Kangkung", "from_unit": "iket", "to_unit": "gram", "factor": "100"},
    {"ingredient": "Madu", "from_unit": "sdm", "to_unit": "mililiter", "factor": "15"},
    {"ingredient": "Kecap", "from_unit": "sdm", "to_unit": "mililiter", "factor": "15"},
]

RECIPES = [
    {
        "title": "Telur Dadar Sayur",
        "servings": 2,
        "ingredients": [
            ("Telur", "2", "butir"),
            ("Kangkung", "1", "iket"),
            ("Wortel", "1", "buah"),
            ("Bawang putih", "2", "siung"),
            ("Cabe", "2", "buah"),
        ],
        "steps": [
            "Kocok telur.",
            "Tambah kangkung, wortel, bawang putih, dan cabe.",
            "Tumis sampai matang.",
            "Sajikan hangat.",
        ],
    },
    {
        "title": "Tumis Tahu Tomat",
        "servings": 2,
        "ingredients": [
            ("Tahu", "3", "potong"),
            ("Tomat", "3", "buah"),
            ("Cabe", "2", "buah"),
            ("Bawang putih", "2", "siung"),
            ("Kangkung", "1", "iket"),
        ],
        "steps": [
            "Potong tahu dan tomat.",
            "Tumis bawang putih dan cabe.",
            "Masak sampai matang.",
        ],
    },
    {
        "title": "Nasi Goreng Bawang",
        "servings": 2,
        "ingredients": [
            ("Nasi", "100", "gram"),
            ("Telur", "1", "butir"),
            ("Bawang putih", "3", "siung"),
            ("Cabe", "2", "buah"),
            ("Kecap", "2", "sdm"),
        ],
        "steps": [
            "Tumis bawang putih dan cabe.",
            "Masukkan nasi dan telur.",
            "Bumbui kecap.",
        ],
    },
    {
        "title": "Pancake Pisang Madu",
        "servings": 3,
        "ingredients": [
            ("Terigu", "100", "gram"),
            ("Pisang", "2", "buah"),
            ("Telur", "1", "butir"),
            ("Susu", "100", "mililiter"),
            ("Mentega", "20", "gram"),
            ("Madu", "2", "sdm"),
        ],
        "steps": [
            "Campur terigu dan susu.",
            "Tambah pisang dan telur.",
            "Panggang sampai keemasan.",
        ],
    },
]
