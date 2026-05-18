import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/article.dart';
import '../models/meal.dart';

class ApiService {
  static const String _base = 'https://www.themealdb.com/api/json/v1/1';

  // Fetch meals by category (filter endpoint) and then fetch details for area
  static Future<List<Meal>> fetchMealsByCategory(
    String category, {
    int limit = 15,
  }) async {
    final url = Uri.parse('$_base/filter.php?c=$category');
    final response = await http.get(url);

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      final meals = (data['meals'] as List?) ?? [];
      final limited = meals.take(limit).toList();

      // create Meal objects from filter response
      final basic = limited
          .map((m) => Meal.fromFilterJson(m as Map<String, dynamic>))
          .toList();

      // fetch details in parallel to get area
      final detailedFutures = basic.map((meal) async {
        try {
          final detail = await fetchMealDetailById(meal.id);
          return Meal(
            id: meal.id,
            name: meal.name,
            thumb: meal.thumb,
            area: detail.area,
          );
        } catch (_) {
          return meal;
        }
      }).toList();

      return await Future.wait(detailedFutures);
    } else {
      throw Exception('Gagal memuat data: ${response.statusCode}');
    }
  }

  static Future<Meal> fetchMealDetailById(String id) async {
    final url = Uri.parse('$_base/lookup.php?i=$id');
    final response = await http.get(url);

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      final meals = data['meals'] as List?;
      if (meals != null && meals.isNotEmpty) {
        return Meal.fromDetailJson(meals[0] as Map<String, dynamic>);
      }
      throw Exception('Detail tidak ditemukan');
    } else {
      throw Exception('Gagal memuat detail: ${response.statusCode}');
    }
  }

  // Return a richer Article-like model for a meal detail (includes source/youtube)
  static Future<Article> fetchMealArticleById(String id) async {
    final url = Uri.parse('$_base/lookup.php?i=$id');
    final response = await http.get(url);

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      final meals = data['meals'] as List?;
      if (meals != null && meals.isNotEmpty) {
        return Article.fromJson(meals[0] as Map<String, dynamic>);
      }
      throw Exception('Detail tidak ditemukan');
    } else {
      throw Exception('Gagal memuat detail: ${response.statusCode}');
    }
  }

  static Future<List<Article>> fetchList(String type, {int limit = 10}) async {
    final url = Uri.parse('$_base/$type/?limit=$limit');
    final response = await http.get(url);

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      final results = data['results'] as List;
      return results.map((item) => Article.fromJson(item)).toList();
    } else {
      throw Exception('Gagal memuat data: ${response.statusCode}');
    }
  }

  static Future<Article> fetchDetail(String type, int id) async {
    final url = Uri.parse('$_base/$type/$id/');
    final response = await http.get(url);

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      return Article.fromJson(data);
    } else {
      throw Exception('Gagal memuat detail: ${response.statusCode}');
    }
  }
}
