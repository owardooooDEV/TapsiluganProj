-- =============================================================================
-- Tapsihan POS - Real Menu & Inventory Seed Data
-- Mirrors lib/data/seed/menu_seed.dart
-- =============================================================================

insert into public.inventory_items (id, name, unit, quantity, low_stock_threshold, cost_per_unit) values
  ('rice',               'Rice',               'servings', 80, 20, null),
  ('egg',                'Egg',                'pcs',      60, 15, null),
  ('beef_tapa',          'Beef Tapa',          'servings', 20,  5, null),
  ('pork_tocino',        'Pork Tocino',        'servings', 20,  5, null),
  ('longganisa',         'Longganisa',         'servings', 20,  5, null),
  ('shanghai',           'Shanghai',           'servings', 20,  5, null),
  ('embutido',           'Embutido',           'servings', 15,  5, null),
  ('daing_na_bangus',    'Daing na Bangus',    'pcs',      15,  5, null),
  ('ham',                'Ham',                'servings', 15,  5, null),
  ('pork_slice',         'Pork Slice',         'servings', 15,  5, null),
  ('fried_chicken',      'Fried Chicken',      'pcs',      15,  5, null),
  ('corned_beef',        'Corned Beef',        'servings', 15,  5, null),
  ('hotdog',             'Hotdog',             'pcs',      25,  8, null),
  ('footlong_hotdog',    'Footlong Hotdog',    'pcs',      20,  6, null),
  ('nuggets',            'Nuggets',            'servings', 15,  5, null),
  ('bihon_noodles',      'Bihon Noodles',      'servings', 15,  5, null),
  ('canton_noodles',     'Canton Noodles',     'servings', 15,  5, null),
  ('miki_bihon_noodles', 'Miki Bihon Noodles', 'servings', 15,  5, null),
  ('lomi_noodles',       'Lomi Noodles',       'servings', 15,  5, null),
  ('porkchop',           'Porkchop',           'pcs',       3,  4, null),
  ('steak',              'Steak',              'servings', 12,  4, null),
  ('sisig',              'Sisig',              'servings',  4,  5, null),
  ('burger_patty',       'Burger Patty',       'pcs',      12,  4, null),
  ('lechon_kawali',      'Lechon Kawali',      'servings', 12,  4, null),
  ('nilagang_baka',      'Nilagang Baka',      'servings',  2,  3, null),
  ('beef_pares',         'Beef Pares',         'servings', 12,  4, null)
on conflict (id) do nothing;

insert into public.meals (id, name, price, category, photo_path, sort_order) values
  -- Silog
  ('tapsilog',                'Tapsilog',                     130, 'silog',      'assets/images/menu/tapsilog.jpg',                 1),
  ('tosilog',                 'Tosilog',                      115, 'silog',      'assets/images/menu/tosilog.jpg',                  2),
  ('longsilog',               'Longsilog',                     90, 'silog',      'assets/images/menu/longsilog.jpg',                3),
  ('shanghai_silog',          'Shanghai Silog',               125, 'silog',      'assets/images/menu/shanghai_silog.jpg',           4),
  ('imbosilog',               'Imbosilog',                     90, 'silog',      'assets/images/menu/imbosilog.jpg',                5),
  ('bangsilog',               'Bangsilog',                    130, 'silog',      'assets/images/menu/bangsilog.jpg',                6),
  ('hamsilog',                'Hamsilog',                      90, 'silog',      'assets/images/menu/hamsilog.jpg',                 7),
  ('porksilog',               'Porksilog',                    118, 'silog',      'assets/images/menu/porksilog.jpg',                8),
  ('chicksilog',              'Chicksilog',                   118, 'silog',      'assets/images/menu/chicksilog.jpg',               9),
  ('cornsilog',               'Cornsilog',                    115, 'silog',      'assets/images/menu/cornsilog.jpg',               10),
  ('hotsilog',                'Hotsilog',                      95, 'silog',      'assets/images/menu/hotsilog.jpg',                11),
  ('footlong_silog',          'Footlong Silog',                95, 'silog',      'assets/images/menu/footlong_silog.jpg',          12),
  ('nugget_silog',            'Nugget Silog',                 110, 'silog',      'assets/images/menu/nugget_silog.jpg',            13),
  ('silog',                   'Silog',                         45, 'silog',      'assets/images/menu/silog.jpg',                   14),
  -- Noodles
  ('bihon',                   'Bihon',                        100, 'noodles',    'assets/images/menu/bihon.jpg',                   15),
  ('canton',                  'Canton',                       110, 'noodles',    'assets/images/menu/canton.jpg',                  16),
  ('miki_bihon',              'Miki Bihon',                   120, 'noodles',    'assets/images/menu/miki_bihon.jpg',              17),
  ('lomi',                    'Lomi',                         110, 'noodles',    'assets/images/menu/lomi.jpg',                    18),
  -- Rice Meals
  ('sizzling_porkchop',       'Sizzling Porkchop w/ Rice',    130, 'rice_meals', 'assets/images/menu/sizzling_porkchop.jpg',       19),
  ('sizzling_steak',          'Sizzling Steak w/ Rice',       135, 'rice_meals', 'assets/images/menu/sizzling_steak.jpg',          20),
  ('sizzling_sisig',          'Sizzling Sisig w/ Rice',       118, 'rice_meals', 'assets/images/menu/sizzling_sisig.jpg',          21),
  ('sizzling_sisig_rice_egg', 'Sizzling Sisig w/ Rice & Egg', 125, 'rice_meals', 'assets/images/menu/sizzling_sisig_rice_egg.jpg', 22),
  ('sizzling_burger',         'Sizzling Burger w/ Rice',      105, 'rice_meals', 'assets/images/menu/sizzling_burger.jpg',         23),
  ('lechon_kawali',           'Lechon Kawali w/ Rice',        130, 'rice_meals', 'assets/images/menu/lechon_kawali.jpg',           24),
  ('nilagang_baka',           'Nilagang Baka w/ Rice',        145, 'rice_meals', 'assets/images/menu/nilagang_baka.jpg',           25),
  ('beef_pares',              'Beef Pares w/ Rice',           145, 'rice_meals', 'assets/images/menu/beef_pares.jpg',              26),
  -- Extras
  ('extra_egg',               'Extra Egg',                     25, 'extras',     null,                                             27),
  ('extra_rice',              'Extra Rice',                    20, 'extras',     null,                                             28)
on conflict (id) do nothing;

insert into public.meal_ingredients (meal_id, inventory_item_id, qty_per_meal) values
  ('tapsilog', 'rice', 1), ('tapsilog', 'egg', 1), ('tapsilog', 'beef_tapa', 1),
  ('tosilog', 'rice', 1), ('tosilog', 'egg', 1), ('tosilog', 'pork_tocino', 1),
  ('longsilog', 'rice', 1), ('longsilog', 'egg', 1), ('longsilog', 'longganisa', 1),
  ('shanghai_silog', 'rice', 1), ('shanghai_silog', 'egg', 1), ('shanghai_silog', 'shanghai', 1),
  ('imbosilog', 'rice', 1), ('imbosilog', 'egg', 1), ('imbosilog', 'embutido', 1),
  ('bangsilog', 'rice', 1), ('bangsilog', 'egg', 1), ('bangsilog', 'daing_na_bangus', 1),
  ('hamsilog', 'rice', 1), ('hamsilog', 'egg', 1), ('hamsilog', 'ham', 1),
  ('porksilog', 'rice', 1), ('porksilog', 'egg', 1), ('porksilog', 'pork_slice', 1),
  ('chicksilog', 'rice', 1), ('chicksilog', 'egg', 1), ('chicksilog', 'fried_chicken', 1),
  ('cornsilog', 'rice', 1), ('cornsilog', 'egg', 1), ('cornsilog', 'corned_beef', 1),
  ('hotsilog', 'rice', 1), ('hotsilog', 'egg', 1), ('hotsilog', 'hotdog', 1),
  ('footlong_silog', 'rice', 1), ('footlong_silog', 'egg', 1), ('footlong_silog', 'footlong_hotdog', 1),
  ('nugget_silog', 'rice', 1), ('nugget_silog', 'egg', 1), ('nugget_silog', 'nuggets', 1),
  ('silog', 'rice', 1), ('silog', 'egg', 1),
  ('bihon', 'bihon_noodles', 1),
  ('canton', 'canton_noodles', 1),
  ('miki_bihon', 'miki_bihon_noodles', 1),
  ('lomi', 'lomi_noodles', 1),
  ('sizzling_porkchop', 'rice', 1), ('sizzling_porkchop', 'porkchop', 1),
  ('sizzling_steak', 'rice', 1), ('sizzling_steak', 'steak', 1),
  ('sizzling_sisig', 'rice', 1), ('sizzling_sisig', 'sisig', 1),
  ('sizzling_sisig_rice_egg', 'rice', 1), ('sizzling_sisig_rice_egg', 'sisig', 1), ('sizzling_sisig_rice_egg', 'egg', 1),
  ('sizzling_burger', 'rice', 1), ('sizzling_burger', 'burger_patty', 1),
  ('lechon_kawali', 'rice', 1), ('lechon_kawali', 'lechon_kawali', 1),
  ('nilagang_baka', 'rice', 1), ('nilagang_baka', 'nilagang_baka', 1),
  ('beef_pares', 'rice', 1), ('beef_pares', 'beef_pares', 1),
  ('extra_egg', 'egg', 1),
  ('extra_rice', 'rice', 1)
on conflict (meal_id, inventory_item_id) do nothing;
