import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:recipe_apps_main/app/constants/api_constants.dart';
import 'package:recipe_apps_main/app/data/recipes_model.dart';
import 'package:recipe_apps_main/app/modules/recipes/controllers/recipes_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:image_picker/image_picker.dart';

class AddRecipeController extends GetxController {
  var isSubmitting = false.obs; // Untuk loading saat submit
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

  // Fungsi untuk memilih gambar
  Future<void> pickImage() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: ImageSource.gallery);
    if (picked != null) {
      pickedImage.value = File(picked.path);
    }
  }

  // Fungsi untuk menambahkan resep
  Future<void> addRecipe() async {
    isSubmitting.value = true; // Mulai loading

    final title = titleController.text.trim();
    final desc = descController.text.trim();
    final method = methodController.text.trim();
    final ingredients = ingredientController.text.trim();
    final photo = pickedImage.value;

    // Validasi form
    if ([title, desc, method, ingredients].any((e) => e.isEmpty) ||
        photo == null ||
        !photo.existsSync()) {
      Get.snackbar("Error", "Please fill all fields and select a valid image.");
      isSubmitting.value = false;
      return;
    }

    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('auth_token') ?? '';

      final request = http.MultipartRequest(
        'POST',
        Uri.parse(
            ApiConstants.recipes), // Pastikan ApiConstants.recipes sudah benar
      );

      // Menambahkan header Authorization
      request.headers['Authorization'] = 'Bearer $token';
      request.fields['title'] = title;
      request.fields['description'] = desc;
      request.fields['cooking_method'] = method;
      request.fields['ingredients'] = ingredients;

      // Menambahkan file gambar
      request.files.add(await http.MultipartFile.fromPath('photo', photo.path));

      final streamed = await request.send();
      final response = await http.Response.fromStream(streamed);

      print('Add recipe response body: ${response.body}');

      if (response.statusCode == 201) {
        // Pada AddRecipeController setelah sukses menambah resep
        Get.snackbar("Success", "Recipe created successfully");

        var responseData = json.decode(response
            .body); // Perbaiki di sini, sebelumnya responseData belum didefinisikan
        final newRecipe = Recipe.fromJson(responseData['data']);
        RecipesController recipeController = Get.find();
        recipeController.recipes
            .insert(0, newRecipe); // Menyisipkan di atas list

        clearForm(); // Clear form setelah berhasil menambah resep
        Get.back(); // Menutup halaman Add Recipe setelah sukses
      } else {
        final body = json.decode(response.body);
        Get.snackbar("Error", body['message'] ?? 'Failed to create recipe');
      }
    } catch (e) {
      print("Add recipe error: $e");
      Get.snackbar("Error", "Something went wrong");
    } finally {
      isSubmitting.value = false; // Selesai loading
    }
  }

  // Fungsi untuk membersihkan form
  void clearForm() {
    titleController.clear();
    descController.clear();
    methodController.clear();
    ingredientController.clear();
    pickedImage.value = null;
  }
}
