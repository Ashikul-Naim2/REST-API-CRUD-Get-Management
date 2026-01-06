import 'package:get/get.dart';
import 'package:productapp/models/post_model.dart';
import 'package:productapp/service/post_service.dart';

class PostController extends GetxController {
  final PostService _service = PostService();

  var posts = <Post>[].obs;
  var loading = false.obs;
  var error = RxnString();

  @override
  void onInit() {
    super.onInit();
    fetchPosts();
  }

  Future<void> fetchPosts() async {
    loading.value = true;
    error.value = null;
    try {
      final items = await _service.getPosts();
      posts.assignAll(items.take(20));
    } catch (e) {
      error.value = e.toString();
    } finally {
      loading.value = false;
    }
  }

  Future<void> addPost() async {
    final newPost = Post(userId: 1, title: 'New post', body: 'From GetX');
    try {
      final created = await _service.createPost(newPost);
      posts.insert(0, created);
    } catch (e) {
      error.value = e.toString();
    }
  }

  Future<void> putPost(Post post) async {
    final updated = post.copyWith(title: '${post.title} (PUT)');
    try {
      final result = await _service.updatePostPut(updated);
      final idx = posts.indexWhere((p) => p.id == result.id);
      if (idx != -1) posts[idx] = result;
    } catch (e) {
      error.value = e.toString();
    }
  }

  Future<void> patchPost(Post post) async {
    try {
      final result = await _service.updatePostPatch(post.id!, {
        'title': 'Patched title',
      });
      final idx = posts.indexWhere((p) => p.id == result.id);
      if (idx != -1) posts[idx] = result;
    } catch (e) {
      error.value = e.toString();
    }
  }

  Future<void> deletePost(Post post) async {
    try {
      await _service.deletePost(post.id!);
      posts.removeWhere((p) => p.id == post.id);
    } catch (e) {
      error.value = e.toString();
    }
  }
}
