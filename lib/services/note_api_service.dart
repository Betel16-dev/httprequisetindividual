import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:ass23/models/note_model.dart';

class ApiService {
  static const String _baseUrl = 'https://jsonplaceholder.typicode.com';

  Future<List<Post>> fetchPosts() async {
    try {
      final response = await http.get(Uri.parse('$_baseUrl/posts')).timeout(const Duration(seconds: 10));
      if (response.statusCode == 200) {
        final List data = json.decode(response.body);
        return data.map((json) => Post.fromJson(json)).toList();
      } else {
        throw HttpException('Server error: ${response.statusCode}');
      }
    } on SocketException {
      throw const HttpException('Connection timeout. Check your internet connection.');
    } catch (e) {
      throw HttpException(e.toString());
    }
  }

  Future<Post> createPost(Post post) async {
    try {
      final response = await http.post(
        Uri.parse('$_baseUrl/posts'),
        headers: {'Content-Type': 'application/json; charset=UTF-8'},
        body: json.encode(post.toJson()),
      );
      if (response.statusCode == 201) {
        return Post.fromJson(json.decode(response.body));
      } else {
        throw HttpException('Failed to create post: ${response.statusCode}');
      }
    } catch (e) {
      throw HttpException(e.toString());
    }
  }

  Future<Post> updatePost(Post post) async {
    try {
      // 🔥 FIX 500 ERROR: JSONPlaceholder doesn't know custom IDs > 100.
      // If the ID is a custom local entry, skip the HTTP PUT call and return
      // the updated post directly to update the UI without failing.
      if (post.id != null && post.id! > 100) {
        return post;
      }

      final response = await http.put(
        Uri.parse('$_baseUrl/posts/${post.id}'),
        headers: {'Content-Type': 'application/json; charset=UTF-8'},
        body: json.encode(post.toJson()),
      );

      if (response.statusCode == 200) {
        return Post.fromJson(json.decode(response.body));
      } else {
        throw HttpException('Failed to update post: ${response.statusCode}');
      }
    } catch (e) {
      throw HttpException(e.toString());
    }
  }

  Future<void> deletePost(int id) async {
    try {
      // Safe guard for deletion of local posts on a mock server
      if (id > 100) return;

      final response = await http.delete(Uri.parse('$_baseUrl/posts/$id'));
      if (response.statusCode != 200 && response.statusCode != 204) {
        throw HttpException('Failed to delete post: ${response.statusCode}');
      }
    } catch (e) {
      throw HttpException(e.toString());
    }
  }
}