import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../../../data/recipes_model.dart';
import '../../../constants/api_constants.dart';

class RecipesController extends GetxController {
  var recipes = <Recipe>[].obs;
  var isLoading = true.obs;
  var isSubmitting = false.obs;
  final titleController = TextEditingController();
  final descController = TextEditingController();
  final methodController = TextEditingController();
  final ingredientController = TextEditingController();
  var pickedImage = Rxn<File>();

  @override
  void onInit() {
    super.onInit();
    fetchRecipes();
  }

  @override
  void onClose() {
    titleController.dispose();
    descController.dispose();
    methodController.dispose();
    ingredientController.dispose();
    super.onClose();
  }

  // Fetch all recipes
  Future<void> fetchRecipes() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('auth_token') ?? '';

    if (token.isEmpty) {
      Get.snackbar("Unauthorized", "Please login first");
      isLoading.value = false;
      Get.offAllNamed('/login');
      return;
    }

    try {
      final response = await http.get(
        Uri.parse(ApiConstants.recipes),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final responseData = json.decode(response.body);
        final recipeList = responseData['data']['data'];

        if (recipeList is List) {
          recipes.value =
              recipeList.map((json) => Recipe.fromJson(json)).toList();
        }
      } else {
        final errorData = json.decode(response.body);
        Get.snackbar("Error", errorData['message'] ?? 'Failed to fetch data');
      }
    } catch (error) {
      Get.snackbar("Error", "An error occurred while fetching recipes");
    } finally {
      isLoading.value = false;
    }
  }

  // Delete a recipe
  Future<void> deleteRecipe(int id) async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('auth_token') ?? '';

    if (token.isEmpty) {
      Get.snackbar("Unauthorized", "Please login first");
      return;
    }

    try {
      final response = await http.delete(
        Uri.parse(ApiConstants.recipeDetail(id)),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        Get.snackbar("Success", "Recipe deleted successfully");
        fetchRecipes();
      } else {
        Get.snackbar("Error", "Failed to delete recipe");
      }
    } catch (e) {
      Get.snackbar("Error", "Something went wrong");
    }
  }

  // Fetch a recipe by ID for editing
  Future<void> fetchRecipeById(int id) async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('auth_token') ?? '';

    if (token.isEmpty) {
      Get.snackbar("Unauthorized", "Please login first");
      return;
    }

    try {
      final response = await http.get(
        Uri.parse(ApiConstants.recipeDetail(id)),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final responseData = json.decode(response.body);
        final recipeData = responseData['data'];

        titleController.text = recipeData['title'];
        descController.text = recipeData['description'];
        methodController.text = recipeData['cooking_method'];
        ingredientController.text = recipeData['ingredients'];
      } else {
        Get.snackbar("Error", "Failed to fetch recipe");
      }
    } catch (error) {
      Get.snackbar("Error", "An error occurred while fetching recipe");
    }
  }
}
