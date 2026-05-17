import 'package:flutter/material.dart';
import 'package:ass23/models/note_model.dart';
import 'package:ass23/services/note_api_service.dart';

class PostProvider with ChangeNotifier {
  final ApiService _apiService = ApiService();

  List<Post> _posts = [];
  bool _isLoading = false;
  String _errorMessage = '';

  List<Post> get posts => _posts;
  bool get isLoading => _isLoading;
  String get errorMessage => _errorMessage;

  void clearError() {
    _errorMessage = '';
    notifyListeners();
  }

  Future<void> loadPosts() async {
    _isLoading = true;
    _errorMessage = '';
    notifyListeners();

    try {
      _posts = await _apiService.fetchPosts();
    } catch (e) {
      _errorMessage = e.toString().replaceAll('HttpException: ', '');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> addPost(Post post) async {
    _isLoading = true;
    notifyListeners();

    try {
      final newPost = await _apiService.createPost(post);

      // 🔥 HIGH-PRECISION MICROSECONDS FIX: Gives every note a unique ID
      // so deleting or updating one note doesn't mistakenly impact others.
      final uniqueId = DateTime.now().microsecondsSinceEpoch;
      final uniquelyIdPost = newPost.copyWith(id: uniqueId);

      _posts.insert(0, uniquelyIdPost);
      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceAll('HttpException: ', '');
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> editPost(Post post) async {
    _isLoading = true;
    notifyListeners();

    try {
      // Calls updated service layout that shortcuts custom local IDs safely
      final updatedPost = await _apiService.updatePost(post);

      final index = _posts.indexWhere((p) => p.id == post.id);
      if (index != -1) {
        _posts[index] = updatedPost;
      }
      _errorMessage = ''; // Wipe out any legacy error messages
      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceAll('HttpException: ', '');
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> removePost(int id) async {
    _isLoading = true;
    notifyListeners();

    try {
      await _apiService.deletePost(id);
      _posts.removeWhere((p) => p.id == id);
      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceAll('HttpException: ', '');
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}