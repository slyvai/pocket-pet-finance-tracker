# Finance Pet Tracker (Flutter)

A finance tracker with a virtual pet companion, matching the mockups:
Home → Add Saving / Add Expenses → Success screen (earn pet food) → feed
the pet on the Pet page.

## Flow implemented
1. **Home** — monthly summary (saving vs. expenses), saving goals with
   progress bars, recent activity. Tap the green **+** button to add a
   saving or an expense.
2. **Add Expenses** — amount, category chips (Food/Transport/Shopping/Other),
   date, quick tip. Saving it grants the pet a 🍩 Donut.
3. **Add Saving** — amount, saving-goal dropdown, date. Saving it grants
   the pet a 🐟 Fish Treat and adds the amount to that goal's progress.
4. **Success screen** — shows the reward just earned, with "Back to home"
   and "Check History" actions.
5. **Pet page** — shows the pet's name, level and exp bar. The pet gets
   hungry after 12 hours without food ("I'm hungry, I need food plz").
   Tap the food button to open the food inventory (grid, locked items
   greyed out with a lock icon) and pick a treat to feed the pet —
   it says "Yummy!" and gains exp, leveling up over time.
6. **History** — full list of every saving/expense entry.
7. Bottom navigation: Home / Pet / (+) / History / User, matching the
   mockups (the User tab is a placeholder for future profile settings).

## Database
Everything is stored locally with `sqflite` (see `lib/database/db_helper.dart`):
- `transactions` — every saving/expense entry
- `saving_goals` — goals with target + running total (seeded with one
  "College Fund" goal — add more via `DBHelper.insertSavingGoal`)
- `pet` — single row: name, exp, level, last-fed timestamp
- `food_items` — the pet's food inventory, earned automatically each
  time you save or record an expense

## Replacing the placeholder art
The mockups use custom illustrations (pet character, room background,
food icons). This build uses emoji + solid colors as stand-ins so it
runs immediately without any image assets. To drop in your real art:
- Put image files in `assets/images/`
- In `lib/pages/pet_page.dart`, swap the `Text('🐱', ...)` widgets and the
  gradient `Container` (room background) for `Image.asset(...)`
- In `lib/models/pet_model.dart` / `db_helper.dart`, swap the `emoji`
  field on `FoodItem` for an asset path, and render it with
  `Image.asset` instead of `Text` in `pet_page.dart`'s food grid
- Same idea for the success-screen reward icon in `success_page.dart`

## Running it
```bash
flutter pub get
flutter run
```

Requires a Flutter SDK (3.x) with sqflite's native platform support
(Android/iOS/desktop with FFI — for pure web/desktop testing without a
device, consider `sqflite_common_ffi`).
