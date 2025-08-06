import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/add_recipe_controller.dart';

class AddRecipePage extends StatelessWidget {
  final AddRecipeController controller = Get.put(AddRecipeController());

  AddRecipePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Add New Recipe'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: SingleChildScrollView(
          child: Column(
            children: [
              const Text("Add Recipe",
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
              const SizedBox(height: 10),

              // Title Field
              TextField(
                controller: controller.titleController,
                decoration: const InputDecoration(labelText: "Title"),
              ),
              const SizedBox(height: 10),

              // Description Field
              TextField(
                controller: controller.descController,
                decoration: const InputDecoration(labelText: "Description"),
              ),
              const SizedBox(height: 10),

              // Cooking Method Field
              TextField(
                controller: controller.methodController,
                decoration: const InputDecoration(labelText: "Cooking Method"),
              ),
              const SizedBox(height: 10),

              // Ingredients Field
              TextField(
                controller: controller.ingredientController,
                decoration: const InputDecoration(labelText: "Ingredients"),
              ),
              const SizedBox(height: 10),

              // Image Picker
              Obx(() {
                return controller.pickedImage.value != null
                    ? Column(
                        children: [
                          Image.file(controller.pickedImage.value!,
                              height: 100),
                          TextButton(
                            onPressed: controller.pickImage,
                            child: const Text("Change Image"),
                          ),
                        ],
                      )
                    : TextButton(
                        onPressed: controller.pickImage,
                        child: const Text("Pick Image"),
                      );
              }),

              const SizedBox(height: 16),

              // Submit Button
              Obx(() {
                return controller.isSubmitting.value
                    ? const CircularProgressIndicator()
                    : ElevatedButton(
                        onPressed: controller.addRecipe,
                        child: const Text("Submit"),
                      );
              }),
            ],
          ),
        ),
      ),
    );
  }
}
