import 'package:flutter/material.dart';
import 'package:flutter_application_1/Teacher/teacher_data_Controller.dart';
import 'package:google_fonts/google_fonts.dart';

class TeacherHome extends StatelessWidget {
  const TeacherHome({super.key}); // 🔥 lang removed

  @override
  Widget build(BuildContext context) {
    final data = TeacherDataController();
    
    // Theme Colors
    const Color primaryNavy = Color(0xFF1A237E);

    return ListenableBuilder(
      listenable: data,
      builder: (context, _) => Scaffold(
        backgroundColor: const Color(0xFFF8FAFC),
        appBar: AppBar(
          title: Text(
            "Overview", 
            style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.bold)
          ),
          backgroundColor: Colors.white,
          foregroundColor: primaryNavy,
          elevation: 0.5,
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Welcome back, Teacher",
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 22, 
                  fontWeight: FontWeight.w800, 
                  color: primaryNavy
                ),
              ),
              const SizedBox(height: 4),
              Text(
                "Here is what's happening with your content.",
                style: TextStyle(color: Colors.grey.shade600, fontSize: 14),
              ),
              const SizedBox(height: 24),
              
              // First Row: Core Content
              _row(
                _statCard("Materials", data.totalMaterials.toString(), Colors.blue, Icons.description_rounded),
                _statCard("Quizzes", data.totalQuizzes.toString(), Colors.purple, Icons.quiz_rounded),
              ),
              
              const SizedBox(height: 16),
              
              // Second Row: Submission Status
              _row(
                _statCard("Pending", data.pendingCount.toString(), Colors.orange, Icons.hourglass_empty_rounded),
                _statCard("Accepted", data.acceptedCount.toString(), Colors.green, Icons.check_circle_outline_rounded),
              ),
              
              const SizedBox(height: 16),
              
              // Full Width: Rejected/Action Required
              _statCard("Rejected", data.rejectedCount.toString(), Colors.red, Icons.cancel_outlined, fullWidth: true),
            ],
          ),
        ),
      ),
    );
  }

  Widget _row(Widget c1, Widget c2) => Row(
    children: [
      Expanded(child: c1), 
      const SizedBox(width: 16), 
      Expanded(child: c2)
    ]
  );

  Widget _statCard(String label, String value, Color color, IconData icon, {bool fullWidth = false}) {
    return Container(
      width: fullWidth ? double.infinity : null,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.grey.shade100),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: fullWidth ? CrossAxisAlignment.center : CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: color, size: 24),
          ),
          const SizedBox(height: 16),
          Text(
            value,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 32, 
              color: const Color(0xFF1E293B), 
              fontWeight: FontWeight.bold
            ),
          ),
          Text(
            label,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 14, 
              color: Colors.grey.shade500,
              fontWeight: FontWeight.w600
            ),
          ),
        ],
      ),
    );
  }
}