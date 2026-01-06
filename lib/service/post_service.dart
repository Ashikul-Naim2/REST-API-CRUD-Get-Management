import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:productapp/models/post_model.dart';

class PostService {
  static const String baseUrl = 'https://jsonplaceholder.typicode.com/posts';

  // GET /posts
  Future<List<Post>> getPosts() async {
    final res = await http.get(Uri.parse(baseUrl));
    if (res.statusCode == 200) {
      final List data = jsonDecode(res.body);
      return data.map((e) => Post.fromJson(e)).toList();
    }
    throw Exception('Failed to load posts: ${res.statusCode}');
  }

  // POST /posts
  Future<Post> createPost(Post post) async {
    final res = await http.post(
      Uri.parse(baseUrl),
      headers: {'Content-Type': 'application/json; charset=UTF-8'},
      body: jsonEncode(post.toJson()),
    );
    if (res.statusCode == 201 || res.statusCode == 200) {
      return Post.fromJson(jsonDecode(res.body));
    }
    throw Exception('Failed to create post: ${res.statusCode}');
  }

  // PUT /posts/{id}
  Future<Post> updatePostPut(Post post) async {
    final url = '$baseUrl/${post.id}';
    final res = await http.put(
      Uri.parse(url),
      headers: {'Content-Type': 'application/json; charset=UTF-8'},
      body: jsonEncode(post.toJson()),
    );
    if (res.statusCode == 200) {
      return Post.fromJson(jsonDecode(res.body));
    }
    throw Exception('Failed to update (PUT): ${res.statusCode}');
  }

  // PATCH /posts/{id}
  Future<Post> updatePostPatch(int id, Map<String, dynamic> patchBody) async {
    final url = '$baseUrl/$id';
    final res = await http.patch(
      Uri.parse(url),
      headers: {'Content-Type': 'application/json; charset=UTF-8'},
      body: jsonEncode(patchBody),
    );
    if (res.statusCode == 200) {
      return Post.fromJson(jsonDecode(res.body));
    }
    throw Exception('Failed to update (PATCH): ${res.statusCode}');
  }

  // DELETE /posts/{id}
  Future<void> deletePost(int id) async {
    final url = '$baseUrl/$id';
    final res = await http.delete(Uri.parse(url));
    if (res.statusCode != 200 && res.statusCode != 204) {
      throw Exception('Failed to delete: ${res.statusCode}');
    }
  }
}
