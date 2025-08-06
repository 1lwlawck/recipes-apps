import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:recipe_apps_main/app/constants/api_constants.dart';
import 'package:recipe_apps_main/app/data/recipes_model.dart';
import 'package:recipe_apps_main/app/modules/recipes/controllers/recipes_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

class UpdateController extends GetxController {
  var isSubmitting = false.obs;
  final titleController = TextEditingController();
  final descController = TextEditingController();
  final methodController = TextEditingController();
  final ingredientController = TextEditingController();
  var pickedImage = Rxn<File>();

  @override
  void onClose() {
    titleController.dispose();
    descController.dispose();
    methodController.dispose();
    ingredientController.dispose();
    super.onClose();
  }

  Future<void> fetchRecipeById(int id) async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('auth_token') ?? '';

    try {
      final response = await http.get(
        Uri.parse('${ApiConstants.recipes}/$id'),
        headers: {'Authorization': 'Bearer $token'},
      );

      if (response.statusCode == 200) {
        final responseData = json.decode(response.body);
        final recipeData = responseData['data'];

        // Set data to controllers
        titleController.text = recipeData['title'];
        descController.text = recipeData['description'];
        methodController.text = recipeData['cooking_method'];
        ingredientController.text = recipeData['ingredients'];
      }
    } catch (e) {
      print("Error: $e");
      Get.snackbar("Error", "Failed to fetch recipe");
    }
  }

  Future<void> updateRecipe(int id) async {
    isSubmitting.value = true;
    final title = titleController.text.trim();
    final desc = descController.text.trim();
    final method = methodController.text.trim();
    final ingredients = ingredientController.text.trim();
    final photo = pickedImage.value;

    if ([title, desc, method, ingredients].any((e) => e.isEmpty)) {
      Get.snackbar("Error", "Please fill all fields.");
      isSubmitting.value = false;
      return;
    }

    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('auth_token') ?? '';

      final request = http.MultipartRequest(
        'PUT',
        Uri.parse('${ApiConstants.recipes}/$id'),
      );

      request.headers['Authorization'] = 'Bearer $token';
      request.fields['title'] = title;
      request.fields['description'] = desc;
      request.fields['cooking_method'] = method;
      request.fields['ingredients'] = ingredients;

      // If a new image is picked, include it in the update
      if (photo != null) {
        request.files
            .add(await http.MultipartFile.fromPath('photo', photo.path));
      }

      final streamed = await request.send();
      final response = await http.Response.fromStream(streamed);

      if (response.statusCode == 200) {
        final responseData = json.decode(response.body);
        Get.snackbar("Success", "Recipe updated successfully");

        // Update recipe list after edit
        final updatedRecipe = Recipe.fromJson(responseData['data']);
        final recipeController = Get.find<RecipesController>();
        final index = recipeController.recipes
            .indexWhere((recipe) => recipe.id == updatedRecipe.id);
        if (index != -1) {
          recipeController.recipes[index] = updatedRecipe;
        }

        Get.back(); // Close the dialog after success
      } else {
        final errorData = json.decode(response.body);
        Get.snackbar(
            "Error", errorData['message'] ?? 'Failed to update recipe');
      }
    } catch (e) {
      print("Error: $e");
      Get.snackbar("Error", "Something went wrong");
    } finally {
      isSubmitting.value = false;
    }
  }
}
