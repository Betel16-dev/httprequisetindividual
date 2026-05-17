import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:ass23/providers/note_provider.dart';
import 'note_detail_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  Color _getCategoryBgColor(String category) {
    switch (category) {
      case 'Flutter': return const Color(0xFFE0F2FE);   // Crisp Ocean Pastel
      case 'Python': return const Color(0xFFF0FDF4);    // Fresh Mint Field
      case 'Security': return const Color(0xFFFFF1F2);  // Rosewater Vulnerability Tint
      default: return const Color(0xFFFFFFFF);         // Clean Studio White
    }
  }

  Color _getCategoryAccentColor(String category) {
    switch (category) {
      case 'Flutter': return const Color(0xFF0369A1);   // Deep Sky Blue Text
      case 'Python': return const Color(0xFF15803D);    // Deep Grass Emerald
      case 'Security': return const Color(0xFFBE123C);  // Velvet Crimson Crimson
      default: return const Color(0xFF7E22CE);         // Premium Regal Purple Accent
    }
  }

  @override
  Widget build(BuildContext context) {
    final postProvider = Provider.of<PostProvider>(context);

    // Dynamic error handling listener emulation inside structural framework build block
    if (postProvider.errorMessage.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(postProvider.errorMessage),
            backgroundColor: Colors.redAccent,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
        );
        postProvider.clearError();
      });
    }

    return Scaffold(
      backgroundColor: Colors.purple[50], // Styled light purple canvas preserved
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Text(
              'Daily Notes',
              style: TextStyle(
                  fontWeight: FontWeight.w900,
                  fontSize: 25,
                  color: Colors.purple[800],
                  letterSpacing: -0.8
              ),
            ),
            Text(
              'notes workspace',
              style: TextStyle(
                  fontSize: 11,
                  color: Colors.purple[600],
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.8
              ),
            ),
          ],
        ),
        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.transparent,
      ),
      body: postProvider.isLoading && postProvider.posts.isEmpty
          ? const Center(child: CircularProgressIndicator(color: Color(0xFF7E22CE)))
          : RefreshIndicator(
        color: const Color(0xFF7E22CE),
        onRefresh: () => postProvider.loadPosts(),
        child: Builder(
          builder: (context) {
            // Keep IDs > 100 to clear standard dummy placeholder items
            final userNotes = postProvider.posts.where((note) => note.id != null && note.id! > 100).toList();

            if (userNotes.isEmpty) {
              return Center(
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.space_dashboard_rounded, size: 56, color: Colors.purple[300]),
                      const SizedBox(height: 16),
                      Text(
                        'Your note stick is empty.',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.purple[800]),
                      ),
                      const SizedBox(height: 4),
                      Text('Tap "write note" to write your first entry.', style: TextStyle(color: Colors.purple[400])),
                    ],
                  ),
                ),
              );
            }

            // Double column layout sorting logic
            final leftColumnNotes = <dynamic>[];
            final rightColumnNotes = <dynamic>[];
            for (var i = 0; i < userNotes.length; i++) {
              if (i % 2 == 0) {
                leftColumnNotes.add(userNotes[i]);
              } else {
                rightColumnNotes.add(userNotes[i]);
              }
            }

            return SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      children: leftColumnNotes.map((note) => _buildPremiumCard(context, note)).toList(),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      children: rightColumnNotes.map((note) => _buildPremiumCard(context, note)).toList(),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
      floatingActionButton: Container(
        decoration: BoxDecoration(
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF7E22CE).withValues(alpha: 0.3),
                blurRadius: 22,
                offset: const Offset(0, 8),
              )
            ]
        ),
        child: FloatingActionButton.extended(
          icon: const Icon(Icons.add_rounded, size: 22),
          label: const Text('write note', style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 0.1)),
          backgroundColor: const Color(0xFF7E22CE),
          foregroundColor: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          onPressed: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const PostDetailScreen()),
          ),
        ),
      ),
    );
  }

  Widget _buildPremiumCard(BuildContext context, dynamic note) {
    final bgTileColor = _getCategoryBgColor(note.category);
    final accentColor = _getCategoryAccentColor(note.category);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      width: double.infinity,
      decoration: BoxDecoration(
        color: bgTileColor,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: accentColor.withValues(alpha: 0.12), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF4A0E4E).withValues(alpha: 0.04),
            blurRadius: 12,
            offset: const Offset(0, 5),
          )
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.7),
                    borderRadius: BorderRadius.circular(30),
                  ),
                  child: Text(
                    note.category.toUpperCase(),
                    style: TextStyle(color: accentColor, fontWeight: FontWeight.w900, fontSize: 9, letterSpacing: 0.6),
                  ),
                ),
                Row(
                  children: [
                    GestureDetector(
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => PostDetailScreen(post: note)),
                      ),
                      child: Icon(Icons.edit_rounded, size: 16, color: accentColor.withValues(alpha: 0.6)),
                    ),
                    const SizedBox(width: 10),
                    GestureDetector(
                      onTap: () {
                        Provider.of<PostProvider>(context, listen: false).removePost(note.id!);
                      },
                      child: const Icon(Icons.delete_sweep_rounded, size: 16, color: Colors.redAccent),
                    ),
                  ],
                )
              ],
            ),
            const SizedBox(height: 12),
            Text(
              note.title,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 20, color: Color(0xFF1E293B), height: 1.25, letterSpacing: -0.2),
            ),
            const SizedBox(height: 8),
            Text(
              note.body,
              style: TextStyle(fontSize: 16, color: const Color(0xFF475569).withValues(alpha: 0.9), fontFamily: 'Courier', height: 1.45),
            ),
          ],
        ),
      ),
    );
  }
}