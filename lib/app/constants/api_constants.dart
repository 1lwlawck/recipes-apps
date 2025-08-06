// lib/app/constants/api_constants.dart

class ApiConstants {
  static const String baseUrl = 'https://recipe.incube.id/api';

  static const String login = '$baseUrl/login';
  static const String register = '$baseUrl/register';
  static const String recipes = '$baseUrl/recipes';
  static String recipeDetail(int id) => '$baseUrl/recipes/$id';
}
