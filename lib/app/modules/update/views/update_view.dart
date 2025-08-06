import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/update_controller.dart';

class UpdateView extends StatelessWidget {
  final UpdateController controller = Get.put(UpdateController());

  UpdateView({super.key});

  @override
  Widget build(BuildContext context) {
    final recipeId = Get.parameters['id']; // Ambil ID dari URL
    controller.fetchRecipeById(int.parse(recipeId!)); // Ambil data resep

    return Scaffold(
      appBar: AppBar(title: const Text('Edit Recipe')),
      body: Obx(() {
        if (controller.isSubmitting.value) {
          return const Center(child: CircularProgressIndicator());
        }

        return Padding(
          padding: const EdgeInsets.all(16),
          child: SingleChildScrollView(
            child: Column(
              children: [
                const Text("Edit Recipe",
                    style:
                        TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                const SizedBox(height: 10),

                // Title
                TextField(
                  controller: controller.titleController,
                  decoration: const InputDecoration(labelText: "Title"),
                ),
                const SizedBox(height: 10),

                // Description
                TextField(
                  controller: controller.descController,
                  decoration: const InputDecoration(labelText: "Description"),
                ),
                const SizedBox(height: 10),

                // Cooking Method
                TextField(
                  controller: controller.methodController,
                  decoration:
                      const InputDecoration(labelText: "Cooking Method"),
                ),
                const SizedBox(height: 10),

                // Ingredients
                TextField(
                  controller: controller.ingredientController,
                  decoration: const InputDecoration(labelText: "Ingredients"),
                ),
                const SizedBox(height: 10),

                // Image Picker (for updating the image)
                Obx(() {
                  return controller.pickedImage.value != null
                      ? Column(
                          children: [
                            Image.file(controller.pickedImage.value!,
                                height: 100),
                            TextButton(
                              onPressed: controller.pickedImage.call,
                              child: const Text("Change Image"),
                            )
                          ],
                        )
                      : TextButton(
                          onPressed: controller.pickedImage.call,
                          child: const Text("Pick Image"),
                        );
                }),

                const SizedBox(height: 16),

                // Submit Button
                Obx(() {
                  return controller.isSubmitting.value
                      ? const CircularProgressIndicator()
                      : ElevatedButton(
                          onPressed: () =>
                              controller.updateRecipe(int.parse(recipeId)),
                          child: const Text("Update Recipe"),
                        );
                }),
              ],
            ),
          ),
        );
      }),
    );
  }
}
