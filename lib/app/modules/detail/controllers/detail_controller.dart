import 'dart:convert';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:recipe_apps_main/app/constants/api_constants.dart';
import 'package:recipe_apps_main/app/data/recipes_model.dart';
import 'package:shared_preferences/shared_preferences.dart';

class RecipeDetailController extends GetxController {
  var isLoading = true.obs;
  var recipe = Rxn<Recipe>();

  Future<void> fetchRecipeDetail(int id) async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('auth_token') ?? '';

    try {
      final response = await http.get(
        Uri.parse('${ApiConstants.recipes}/$id'),
        headers: {'Authorization': 'Bearer $token'},
      );

      if (response.statusCode == 200) {
        final responseData = json.decode(response.body);
        recipe.value = Recipe.fromJson(responseData['data']);
      } else {
        Get.snackbar("Error", "Failed to fetch recipe details");
      }
    } catch (e) {
      Get.snackbar("Error", "An error occurred while fetching recipe details");
    } finally {
      isLoading.value = false;
    }
  }
}
