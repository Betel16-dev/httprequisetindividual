import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'note_home_screen.dart';
import '../models/note_model.dart';
import '../../providers/note_provider.dart';

class PostDetailScreen extends StatefulWidget {
  final Post? post;
  const PostDetailScreen({super.key, this.post});

  @override
  State<PostDetailScreen> createState() => _PostDetailScreenState();
}

class _PostDetailScreenState extends State<PostDetailScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _titleController;
  late TextEditingController _bodyController;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.post?.title ?? '');
    _bodyController = TextEditingController(text: widget.post?.body ?? '');
  }

  @override
  void dispose() {
    _titleController.dispose();
    _bodyController.dispose();
    super.dispose();
  }

  void _savePost() async {
    if (_formKey.currentState!.validate()) {
      final postProvider = Provider.of<PostProvider>(context, listen: false);
      bool success;

      if (widget.post == null) {
        final newPost = Post(title: _titleController.text, body: _bodyController.text, userId: 1);
        success = await postProvider.addPost(newPost);
      } else {
        final updatedPost = widget.post!.copyWith(
          title: _titleController.text,
          body: _bodyController.text,
        );
        success = await postProvider.editPost(updatedPost);
      }

      if (success && mounted) {
        Navigator.pop(context);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.post != null;
    final isLoading = Provider.of<PostProvider>(context).isLoading;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(isEdit ? 'Edit Note' : 'New Note', style: const TextStyle(fontWeight: FontWeight.bold)),
        elevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF0F172A),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _titleController,
                enabled: !isLoading,
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                decoration: const InputDecoration(hintText: 'Note Title (e.g., Flutter Setup)', border: InputBorder.none),
                validator: (val) => val == null || val.isEmpty ? 'Title required' : null,
              ),
              const Divider(height: 20, thickness: 1),
              Expanded(
                child: TextFormField(
                  controller: _bodyController,
                  enabled: !isLoading,
                  maxLines: null,
                  keyboardType: TextInputType.multiline,
                  style: const TextStyle(fontSize: 15, fontFamily: 'Courier', height: 1.5),
                  decoration: const InputDecoration(hintText: 'Write code snippets or detailed notes here...', border: InputBorder.none),
                  validator: (val) => val == null || val.isEmpty ? 'Content cannot be empty' : null,
                ),
              ),
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF7E22CE),
                  foregroundColor: Colors.white,
                  minimumSize: const Size.fromHeight(54),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  elevation: 0,
                ),
                onPressed: isLoading ? null : _savePost,
                icon: isLoading
                    ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                    : const Icon(Icons.save_rounded),
                label: Text(
                  isLoading ? 'Processing...' : (isEdit ? 'Update Changes' : 'Save Document'),
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              )
            ],
          ),
        ),
      ),
    );
  }
}