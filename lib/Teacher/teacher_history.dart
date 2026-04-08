import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_fonts/google_fonts.dart';

class HistoryPage extends StatelessWidget {
  final String teacherId;
  const HistoryPage({super.key, required this.teacherId});

  // --- Professional Theme Constants ---
  static const Color primaryNavy = Color(0xFF1E293B);
  static const Color accentBlue = Color(0xFF3B82F6);
  static const Color bgCanvas = Color(0xFFF8FAFC);

  Color _statusColor(String? status) {
    switch (status?.toLowerCase()) {
      case "accepted": return const Color(0xFF10B981);
      case "rejected": return const Color(0xFFEF4444);
      case "pending": return const Color(0xFFF59E0B);
      default: return const Color(0xFF64748B);
    }
  }

  @override
  Widget build(BuildContext context) {
    final materialsRef = FirebaseFirestore.instance
        .collection("materials").doc(teacherId).collection("uploads");

    final quizzesRef = FirebaseFirestore.instance
        .collection("quizzes").doc(teacherId).collection("quizList");

    return Scaffold(
      backgroundColor: bgCanvas,
      appBar: AppBar(
        title: Text("Management Hub", 
          style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w700, color: primaryNavy)),
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: false,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(color: Colors.grey.withOpacity(0.1), height: 1),
        ),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: materialsRef.snapshots(),
        builder: (context, materialsSnap) {
          return StreamBuilder<QuerySnapshot>(
            stream: quizzesRef.snapshots(),
            builder: (context, quizzesSnap) {
              if (!materialsSnap.hasData || !quizzesSnap.hasData) {
                return const Center(child: CircularProgressIndicator(color: accentBlue));
              }

              final materialDocs = materialsSnap.data!.docs;
              final quizDocs = quizzesSnap.data!.docs;

              return ListView(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
                children: [
                  _buildSectionHeader("Academic Resources"),
                  _buildCategoryList("Lessons", materialDocs.where((d) => d['category'] == 'Lesson').toList(), materialsRef, context),
                  _buildCategoryList("Exam Papers", materialDocs.where((d) => d['category'] == 'Exam Paper').toList(), materialsRef, context),
                  _buildCategoryList("Model Papers", materialDocs.where((d) => d['category'] == 'Model Paper').toList(), materialsRef, context),
                  
                  const SizedBox(height: 32),
                  _buildSectionHeader("Interactive Content"),
                  _buildCategoryList("Quizzes", quizDocs, quizzesRef, context),
                ],
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16, left: 4),
      child: Text(title.toUpperCase(),
        style: GoogleFonts.plusJakartaSans(
          fontSize: 13, fontWeight: FontWeight.w800, color: Colors.blueGrey, letterSpacing: 1.2)),
    );
  }

  Widget _buildCategoryList(String title, List<QueryDocumentSnapshot> docs, CollectionReference ref, BuildContext context) {
    if (docs.isEmpty) return const SizedBox.shrink();
    
    return Theme(
      data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
      child: ExpansionTile(
        tilePadding: EdgeInsets.zero,
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(color: accentBlue.withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
          child: const Icon(Icons.folder_open_rounded, color: accentBlue, size: 20),
        ),
        title: Text(title, style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w700, fontSize: 16, color: primaryNavy)),
        subtitle: Text("${docs.length} items", style: const TextStyle(fontSize: 12, color: Colors.grey)),
        children: docs.map((doc) => _buildResourceCard(doc, ref, context)).toList(),
      ),
    );
  }

  Widget _buildResourceCard(QueryDocumentSnapshot doc, CollectionReference ref, BuildContext context) {
    final data = doc.data() as Map<String, dynamic>;
    final status = data["status"] ?? "pending";
    final color = _statusColor(status);

    return Container(
      margin: const EdgeInsets.only(bottom: 12, left: 4, right: 4),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.withOpacity(0.1)),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10, offset: const Offset(0, 4))
        ],
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.all(16),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildBadge(status, color),
            const SizedBox(height: 8),
            Text(data["title"] ?? "Untitled Document", 
              style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w700, fontSize: 15, color: primaryNavy)),
          ],
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Text("${data['level']} • ${data['subject']} • ${data['language']}", 
            style: const TextStyle(fontSize: 12, color: Colors.blueGrey)),
        ),
        trailing: IconButton(
          icon: const Icon(Icons.delete_outline_rounded, color: Colors.redAccent),
          onPressed: () => _confirmDelete(context, ref, doc.id, data["title"] ?? "this item"),
        ),
      ),
    );
  }

  Widget _buildBadge(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(text.toUpperCase(), 
        style: GoogleFonts.plusJakartaSans(fontSize: 9, fontWeight: FontWeight.w900, color: color)),
    );
  }

  Future<void> _confirmDelete(BuildContext context, CollectionReference ref, String id, String title) async {
    final bool? result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text("Confirm Delete"),
        content: Text("Are you sure you want to remove '$title'? This cannot be undone."),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("CANCEL")),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent, elevation: 0),
            onPressed: () => Navigator.pop(context, true),
            child: const Text("DELETE", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );

    if (result == true) {
      await ref.doc(id).delete();
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Successfully deleted $title"), behavior: SnackBarBehavior.floating),
        );
      }
    }
  }
}