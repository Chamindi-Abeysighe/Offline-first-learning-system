import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_fonts/google_fonts.dart';

class HistoryWebPage extends StatelessWidget {
  final String teacherId;
  const HistoryWebPage({super.key, required this.teacherId});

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
        title: Text("Resource Management", 
          style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w700, color: primaryNavy)),
        backgroundColor: Colors.white,
        elevation: 0,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 20),
            child: OutlinedButton.icon(
              onPressed: () {}, 
              icon: const Icon(Icons.download_rounded, size: 18),
              label: const Text("Export CSV"),
              style: OutlinedButton.styleFrom(foregroundColor: Colors.blueGrey),
            ),
          )
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(color: Colors.grey.withOpacity(0.1), height: 1),
        ),
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final bool isWide = constraints.maxWidth > 900;
          
          return StreamBuilder<QuerySnapshot>(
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

                  return SingleChildScrollView(
                    padding: EdgeInsets.symmetric(
                      horizontal: isWide ? 40 : 20, 
                      vertical: 32
                    ),
                    child: Center(
                      child: Container(
                        constraints: const BoxConstraints(maxWidth: 1200),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildHeaderSection("Academic Materials", "${materialDocs.length} Total Files"),
                            const SizedBox(height: 16),
                            _buildWebTable(materialDocs, materialsRef, context, isWide),
                            
                            const SizedBox(height: 48),
                            
                            _buildHeaderSection("Interactive Quizzes", "${quizDocs.length} Active Quizzes"),
                            const SizedBox(height: 16),
                            _buildWebTable(quizDocs, quizzesRef, context, isWide),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              );
            },
          );
        }
      ),
    );
  }

  Widget _buildHeaderSection(String title, String count) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: GoogleFonts.plusJakartaSans(fontSize: 20, fontWeight: FontWeight.w800, color: primaryNavy)),
            Text(count, style: GoogleFonts.inter(fontSize: 14, color: Colors.blueGrey)),
          ],
        ),
      ],
    );
  }

  Widget _buildWebTable(List<QueryDocumentSnapshot> docs, CollectionReference ref, BuildContext context, bool isWide) {
    if (docs.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(40),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.grey.withOpacity(0.1)),
        ),
        child: const Center(child: Text("No records found in this category.", style: TextStyle(color: Colors.grey))),
      );
    }

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.withOpacity(0.1)),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 15, offset: const Offset(0, 4))],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: DataTable(
          headingRowColor: WidgetStateProperty.all(bgCanvas.withOpacity(0.5)),
          horizontalMargin: 24,
          columnSpacing: 24,
          columns: [
            const DataColumn(label: Text("TITLE")),
            if (isWide) const DataColumn(label: Text("SUBJECT")),
            if (isWide) const DataColumn(label: Text("LEVEL")),
            const DataColumn(label: Text("STATUS")),
            const DataColumn(label: Text("ACTIONS")),
          ],
          rows: docs.map((doc) {
            final data = doc.data() as Map<String, dynamic>;
            final status = data["status"] ?? "pending";
            final color = _statusColor(status);

            return DataRow(cells: [
              DataCell(
                Container(
                  constraints: BoxConstraints(maxWidth: isWide ? 300 : 150),
                  child: Text(data["title"] ?? "Untitled", style: const TextStyle(fontWeight: FontWeight.w600)),
                )
              ),
              if (isWide) DataCell(Text(data["subject"] ?? "-")),
              if (isWide) DataCell(Text(data["level"] ?? "-")),
              DataCell(_buildBadge(status, color)),
              DataCell(
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.visibility_outlined, size: 20, color: accentBlue),
                      onPressed: () {},
                      tooltip: "View Details",
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete_outline_rounded, size: 20, color: Colors.redAccent),
                      onPressed: () => _confirmDelete(context, ref, doc.id, data["title"] ?? "item"),
                      tooltip: "Remove Resource",
                    ),
                  ],
                ),
              ),
            ]);
          }).toList(),
        ),
      ),
    );
  }

  Widget _buildBadge(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(text.toUpperCase(), 
        style: GoogleFonts.plusJakartaSans(fontSize: 10, fontWeight: FontWeight.w800, color: color)),
    );
  }

  Future<void> _confirmDelete(BuildContext context, CollectionReference ref, String id, String title) async {
    final bool? result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Delete permanently?"),
        content: Text("This will remove '$title' from the database. This action is irreversible."),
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