/// How hungry someone was before a scanned meal — the mindful-eating
/// question. Optional, asked when saving a scan.
enum MealHunger {
  starving('starving'),
  hungry('hungry'),
  peckish('peckish'),
  notHungry('not_hungry');

  const MealHunger(this.json);

  /// The value stored in `meal_hunger.hunger`.
  final String json;

  /// Null for an unknown value.
  static MealHunger? fromJson(String? value) {
    for (final hunger in values) {
      if (hunger.json == value) return hunger;
    }
    return null;
  }
}
