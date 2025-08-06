import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:recipe_apps_main/app/modules/detail/controllers/detail_controller.dart';

class DetailView extends StatelessWidget {
  final RecipeDetailController controller = Get.put(RecipeDetailController());

  DetailView({super.key});

  @override
  Widget build(BuildContext context) {
    final recipeId = Get.parameters['id']; // Ambil ID dari URL
    controller.fetchRecipeDetail(int.parse(recipeId!));

    return Scaffold(
      appBar: AppBar(
        title: const Text("Recipe Detail"),
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }

        final recipe = controller.recipe.value;

        if (recipe == null) {
          return const Center(child: Text("Recipe not found"));
        }

        return Padding(
          padding: const EdgeInsets.all(16),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Judul
                Text(
                  recipe.title,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 24,
                  ),
                ),
                const SizedBox(height: 10),

                // Gambar
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.network(
                    recipe.photoUrl,
                    height: 200,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(
                      color: Colors.grey[200],
                      child: const Icon(Icons.image_not_supported, size: 40),
                    ),
                  ),
                ),
                const SizedBox(height: 10),

                // Deskripsi
                const Text(
                  "Description",
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                ),
                const SizedBox(height: 5),
                Text(recipe.description),
                const SizedBox(height: 10),

                // Cooking Method
                const Text(
                  "Cooking Method",
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                ),
                const SizedBox(height: 5),
                Text(recipe.cookingMethod),
                const SizedBox(height: 10),

                // Ingredients
                const Text(
                  "Ingredients",
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                ),
                const SizedBox(height: 5),
                Text(recipe.ingredients),
                const SizedBox(height: 20),

                // Tombol untuk Edit atau Kembali ke daftar resep
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    ElevatedButton(
                      onPressed: () {
                        Get.toNamed('/update/${recipe.id}');
                      },
                      child: const Text("Edit Recipe"),
                    ),
                    ElevatedButton(
                      onPressed: () {
                        Get.back();
                      },
                      child: const Text("Back to Recipes"),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      }),
    );
  }
}
