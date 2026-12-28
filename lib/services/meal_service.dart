import 'dart:convert';
import 'package:http/http.dart' as http;

import '../models/category.dart';
import '../models/meal.dart';

class MealService {
  static const String baseUrl =
      'https://www.themealdb.com/api/json/v1/1';

  // Get all categories
  Future<List<Category>> getCategories() async {
    final response = await http.get(
      Uri.parse('$baseUrl/categories.php'),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);

      return (data['categories'] as List)
          .map((json) => Category.fromJson(json))
          .toList();
    }

    throw Exception('Failed to load categories');
  }

  // Get meals by category
  Future<List<Meal>> getMealsByCategory(
      String category) async {
    final response = await http.get(
      Uri.parse(
        '$baseUrl/filter.php?c=${Uri.encodeComponent(category)}',
      ),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);

      final meals = data['meals'];

      if (meals == null) return [];

      return (meals as List)
          .map((json) => Meal.fromJson(json))
          .toList();
    }

    throw Exception('Failed to load meals');
  }

  // Search meals
  Future<List<Meal>> searchMeals(
      String query, String category) async {
    final response = await http.get(
      Uri.parse(
        '$baseUrl/search.php?s=${Uri.encodeComponent(query)}',
      ),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);

      final meals = data['meals'];

      if (meals == null) return [];

      return (meals as List)
          .where((json) =>
      json['strCategory'] == category)
          .map((json) => Meal.fromJson(json))
          .toList();
    }

    throw Exception('Failed to search meals');
  }

  // Get meal details
  Future<Meal> getMealDetails(String id) async {
    final response = await http.get(
      Uri.parse('$baseUrl/lookup.php?i=$id'),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);

      final meals = data['meals'];

      if (meals == null || meals.isEmpty) {
        throw Exception('Recipe not found');
      }

      return Meal.fromJson(meals[0]);
    }

    throw Exception('Failed to load recipe details');
  }

  // Get random meal
  Future<Meal> getRandomMeal() async {
    final response = await http.get(
      Uri.parse('$baseUrl/random.php'),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);

      final meals = data['meals'];

      if (meals == null || meals.isEmpty) {
        throw Exception('Random recipe not found');
      }

      return Meal.fromJson(meals[0]);
    }

    throw Exception('Failed to load random recipe');
  }
}
