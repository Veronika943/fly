import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;

// Контроллер GetX: хранит данные и загружает их из интернета
class PostsController extends GetxController {
  // .obs делает переменную наблюдаемой: изменилась - экран обновился
  final titles = <String>[].obs;
  final isLoading = false.obs;
  final error = ''.obs;

  // Вызывается сам, когда контроллер создан
  @override
  void onInit() {
    super.onInit();
    loadPosts();
  }

  Future<void> loadPosts() async {
    isLoading.value = true;
    error.value = '';
    try {
      final response = await http.get(
        Uri.parse('https://jsonplaceholder.typicode.com/posts?_limit=10'),
      );
      if (response.statusCode != 200) {
        throw Exception('сервер ответил ${response.statusCode}');
      }
      final posts = jsonDecode(response.body) as List;
      titles.value = [for (final post in posts) post['title'] as String];
    } catch (e) {
      error.value = 'Не удалось загрузить: $e';
    } finally {
      isLoading.value = false;
    }
  }
}

class PostsPage extends StatelessWidget {
  const PostsPage({super.key});

  @override
  Widget build(BuildContext context) {
    // Get.put создаёт контроллер, при повторном открытии вернёт тот же
    final controller = Get.put(PostsController());

    return Scaffold(
      appBar: AppBar(title: const Text('GetX и HTTP')),
      // Obx следит за .obs-переменными, которые использованы внутри
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }
        if (controller.error.value.isNotEmpty) {
          return Center(child: Text(controller.error.value));
        }
        return ListView.builder(
          itemCount: controller.titles.length,
          itemBuilder: (context, index) => ListTile(
            leading: Text('${index + 1}'),
            title: Text(controller.titles[index]),
          ),
        );
      }),
      floatingActionButton: FloatingActionButton(
        onPressed: controller.loadPosts,
        child: const Icon(Icons.refresh),
      ),
    );
  }
}
