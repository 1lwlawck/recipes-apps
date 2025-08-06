import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../constants/api_constants.dart';

class LoginController extends GetxController {
  var isLoading = false.obs;
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  Future<void> login() async {
    final email = emailController.text.trim();
    final password = passwordController.text.trim();

    if (email.isEmpty || password.isEmpty) {
      Get.snackbar("Error", "Email and Password are required");
      return;
    }

    isLoading.value = true;

    try {
      final response = await http.post(
        Uri.parse(ApiConstants.login),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'email': email,
          'password': password,
        }),
      );

      if (response.statusCode == 200) {
        final responseData = json.decode(response.body);
        final token = responseData['data']['token'];

        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('auth_token', token);

        Get.offAllNamed('/recipes');
      } else {
        final errorData = json.decode(response.body);
        Get.snackbar("Error", errorData['message'] ?? 'Login failed');
      }
    } catch (e) {
      Get.snackbar("Error", "Something went wrong");
      print(e);
    } finally {
      isLoading.value = false;
    }
  }
}
