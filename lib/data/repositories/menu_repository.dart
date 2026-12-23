import '../models/meal.dart';

/// Abstract contract for meal & menu persistence.
/// Replace [InMemoryMenuRepository] with a REST/Firebase/Supabase
/// implementation later without changing any UI screens.
abstract class MenuRepository {
  List<Meal> get itemsSync;
  Future<List<Meal>> getMeals();
  Future<Meal> addMeal(Meal meal);
  Future<Meal> updateMeal(Meal meal);
  Future<void> deleteMeal(String mealId);
}
