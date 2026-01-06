import 'package:flutter/material.dart';
import 'package:productapp/models/post_model.dart';
import 'package:productapp/service/post_service.dart';

class PostListSetStatePage extends StatefulWidget {
  const PostListSetStatePage({super.key});

  @override
  State<PostListSetStatePage> createState() => _PostListSetStatePageState();
}

class _PostListSetStatePageState extends State<PostListSetStatePage> {
  final PostService _service = PostService();
  List<Post> _posts = [];
  bool _loading = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _fetchPosts();
  }

  Future<void> _fetchPosts() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final items = await _service.getPosts();
      setState(() => _posts = items.take(20).toList());
    } catch (e) {
      setState(() => _error = e.toString());
    } finally {
      setState(() => _loading = false);
    }
  }

  Future<void> _addPost() async {
    final newPost = Post(userId: 1, title: 'New post', body: 'From setState');
    try {
      final created = await _service.createPost(newPost);
      setState(() => _posts.insert(0, created));
    } catch (e) {
      _showSnack('Create failed: $e');
    }
  }

  Future<void> _editPost(Post post) async {
    final updated = post.copyWith(title: '${post.title} (PUT)');
    try {
      final result = await _service.updatePostPut(updated);
      setState(() {
        final idx = _posts.indexWhere((p) => p.id == result.id);
        if (idx != -1) _posts[idx] = result;
      });
    } catch (e) {
      _showSnack('PUT failed: $e');
    }
  }

  Future<void> _patchPost(Post post) async {
    try {
      final result = await _service.updatePostPatch(post.id!, {
        'title': 'Patched title',
      });
      setState(() {
        final idx = _posts.indexWhere((p) => p.id == result.id);
        if (idx != -1) _posts[idx] = result;
      });
    } catch (e) {
      _showSnack('PATCH failed: $e');
    }
  }

  Future<void> _deletePost(Post post) async {
    try {
      await _service.deletePost(post.id!);
      setState(() => _posts.removeWhere((p) => p.id == post.id));
    } catch (e) {
      _showSnack('Delete failed: $e');
    }
  }

  void _showSnack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    if (_error != null) {
      return Scaffold(
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(_error!, textAlign: TextAlign.center),
              const SizedBox(height: 8),
              TextButton(onPressed: _fetchPosts, child: const Text('Retry')),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Posts (setState)'),
        actions: [
          IconButton(onPressed: _fetchPosts, icon: const Icon(Icons.refresh)),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _addPost,
        child: const Icon(Icons.add),
      ),
      body: ListView.builder(
        itemCount: _posts.length,
        itemBuilder: (context, index) {
          final post = _posts[index];
          return ListTile(
            title: Text(post.title),
            subtitle: Text(post.body),
            trailing: PopupMenuButton<String>(
              onSelected: (value) {
                switch (value) {
                  case 'put':
                    _editPost(post);
                    break;
                  case 'patch':
                    _patchPost(post);
                    break;
                  case 'delete':
                    _deletePost(post);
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
      ),
    );
  }
}
