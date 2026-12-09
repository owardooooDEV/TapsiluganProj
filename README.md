# Tapsihan POS & Inventory App (UI-First)

A high-contrast, elderly-friendly Flutter POS and inventory tracking app for a local Filipino tapsihan. Designed like a printed receipt and ledger book with `>= 56dp` touch targets, `18sp+` readable typography (Atkinson Hyperlegible), and zero hidden gestures.

## Folder Structure (Feature-First)

```text
lib/
├── main.dart                          # ProviderScope entry point
├── app.dart                           # 4-tab NavigationBar shell (Orders, Menu, Inventory, Summary)
├── core/
│   ├── theme/
│   │   └── app_theme.dart             # Centralized colors, typography, spacing, button & card styles
│   ├── l10n/
│   │   └── app_strings.dart           # Swappable English / Taglish strings (edit defaultLanguage here)
│   └── widgets/
│       ├── labeled_action_button.dart # Accessible >=56dp buttons with mandatory labels
│       ├── confirm_dialog.dart        # Large Yes/No confirmation modal
│       ├── feedback_banner.dart       # High-contrast SnackBar feedback
│       └── currency_formatter.dart    # Peso (₱) formatter
├── data/
│   ├── models/
│   │   ├── meal.dart                  # Meal, MealCategory, MealIngredient
│   │   ├── inventory_item.dart        # InventoryItem, StockUnit
│   │   └── order.dart                 # CompletedOrder, OrderLineItem
│   └── repositories/
│       ├── menu_repository.dart       # Abstract MenuRepository interface
│       ├── inventory_repository.dart  # Abstract InventoryRepository interface
│       ├── order_repository.dart      # Abstract OrderRepository interface
│       ├── in_memory_repositories.dart# In-memory mock implementations
│       ├── mock_seed_data.dart        # Realistic Filipino eatery seed data
│       └── repository_providers.dart  # Riverpod providers binding interfaces -> implementations
└── features/
    ├── pos/                           # POS meal grid, responsive cart panel/sheet, Payment & Change pad
    ├── menu/                          # Add/edit/delete meals, photo picker, ingredient linking
    ├── inventory/                     # Stock list, low-stock badges, +Add / -Reduce bulk number pad
    ├── orders/                        # Completed orders grouped by Today / Yesterday / Date + receipt modal
    └── summary/                       # Today's Sales / Ingredient Cost / Profit + 7-day bar + past days
```

## Where to Plug In a Backend Later

All screens and Riverpod notifiers depend only on the abstract interfaces in `lib/data/repositories/`:
- `MenuRepository`
- `InventoryRepository`
- `OrderRepository`

To connect REST, Firebase, or Supabase later:
1. Create your concrete implementations (e.g. `SupabaseMenuRepository implements MenuRepository`).
2. Swap the 3 provider bindings at the top of `lib/data/repositories/repository_providers.dart`:
   ```dart
   final menuRepositoryProvider = Provider<MenuRepository>(
     (ref) => SupabaseMenuRepository(),
   );
   ```
   No UI screen code needs to be rewritten.

## Customization Quick Links
- **Theme & Colors**: `lib/core/theme/app_theme.dart`
- **Language (English / Taglish)**: `defaultLanguage` in `lib/core/l10n/app_strings.dart`
- **Meal Photos**: Place `.jpg`/`.png` files in `assets/images/meals/` and list them in `availableMealPhotos` in `lib/features/menu/meal_form_sheet.dart`.
