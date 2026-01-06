import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:productapp/models/post_model.dart';
import '../controller/post_controller.dart';

class PostListGetXPage extends StatelessWidget {
  PostListGetXPage({super.key});

  final PostController controller = Get.put(PostController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Posts (GetX)'),
        actions: [
          IconButton(
            onPressed: controller.fetchPosts,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: controller.addPost,
        child: const Icon(Icons.add),
      ),
      body: Obx(() {
        if (controller.loading.value) {
          return const Center(child: CircularProgressIndicator());
        }
        if (controller.error.value != null) {
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(controller.error.value!, textAlign: TextAlign.center),
                const SizedBox(height: 8),
                TextButton(
                  onPressed: controller.fetchPosts,
                  child: const Text('Retry'),
                ),
              ],
            ),
          );
        }
        if (controller.posts.isEmpty) {
          return const Center(child: Text('No posts'));
        }

        return ListView.builder(
          itemCount: controller.posts.length,
          itemBuilder: (context, index) {
            final Post post = controller.posts[index];
            return ListTile(
              title: Text(post.title),
              subtitle: Text(post.body),
              trailing: PopupMenuButton<String>(
                onSelected: (value) {
                  switch (value) {
                    case 'put':
                      controller.putPost(post);
                      break;
                    case 'patch':
                      controller.patchPost(post);
                      break;
                    case 'delete':
                      controller.deletePost(post);
                      break;
                  }
                },
                itemBuilder: (context) => const [
                  PopupMenuItem(value: 'put', child: Text('Edit (PUT)')),
                  PopupMenuItem(value: 'patch', child: Text('Patch (PATCH)')),
                  PopupMenuItem(value: 'delete', child: Text('Delete')),
                ],
              ),
            );
          },
        );
      }),
    );
  }
}
