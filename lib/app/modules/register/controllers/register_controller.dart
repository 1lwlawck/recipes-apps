import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

import '../../../constants/api_constants.dart';

class RegisterController extends GetxController {
  var isLoading = false.obs;
  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  Future<void> register() async {
    final name = nameController.text.trim();
    final email = emailController.text.trim();
    final password = passwordController.text.trim();

    if (name.isEmpty || email.isEmpty || password.isEmpty) {
      Get.snackbar("Error", "Please fill all fields");
      return;
    }

    isLoading.value = true;

    try {
      final response = await http.post(
        Uri.parse(ApiConstants.register),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'name': name,
          'email': email,
          'password': password,
        }),
      );

      if (response.statusCode == 201) {
        final responseData = json.decode(response.body);
        Get.snackbar("Success", responseData['message']);
        Get.offAllNamed('/login');
      } else {
        final errorData = json.decode(response.body);
        Get.snackbar("Error", errorData['message'] ?? 'Registration failed');
      }
    } catch (e) {
      Get.snackbar("Error", "Something went wrong");
      print(e);
    } finally {
      isLoading.value = false;
    }
  }
}
