import 'package:flutter/material.dart';
import 'package:flutter_application_1/Teacher/teacher_data_Controller.dart';
import 'package:google_fonts/google_fonts.dart';

class TeacherHomeWeb extends StatelessWidget {
  const TeacherHomeWeb({super.key});

  @override
  Widget build(BuildContext context) {
    final data = TeacherDataController();
    const Color primaryNavy = Color(0xFF1A237E);

    return ListenableBuilder(
      listenable: data,
      builder: (context, _) => Scaffold(
        backgroundColor: const Color(0xFFF8FAFC),
        // On Web, we often remove the AppBar elevation for a cleaner "Canvas" look
        appBar: AppBar(
          title: Text(
            "Dashboard Overview", 
            style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.bold, fontSize: 20)
          ),
          backgroundColor: Colors.white,
          foregroundColor: primaryNavy,
          elevation: 0,
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(1),
            child: Container(color: Colors.grey.shade200, height: 1),
          ),
        ),
        body: SingleChildScrollView(
          child: Center(
            child: Container(
              // Constraint prevents the dashboard from stretching too wide on 4K monitors
              constraints: const BoxConstraints(maxWidth: 1200),
              padding: const EdgeInsets.symmetric(horizontal: 40.0, vertical: 48.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Welcome back, Teacher",
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 32, // Larger font for Web headers
                      fontWeight: FontWeight.w800, 
                      color: primaryNavy
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    "Manage your curriculum and monitor student engagement metrics.",
                    style: GoogleFonts.inter(color: Colors.grey.shade600, fontSize: 16),
                  ),
                  const SizedBox(height: 48),
                  
                  // Grid-like Wrap for Web responsiveness
                  Wrap(
                    spacing: 24, // Horizontal gap
                    runSpacing: 24, // Vertical gap
                    children: [
                      _statCard("Total Materials", data.totalMaterials.toString(), Colors.blue, Icons.description_rounded, width: 270),
                      _statCard("Active Quizzes", data.totalQuizzes.toString(), Colors.purple, Icons.quiz_rounded, width: 270),
                      _statCard("Pending Review", data.pendingCount.toString(), Colors.orange, Icons.hourglass_empty_rounded, width: 270),
                      _statCard("Accepted Submissions", data.acceptedCount.toString(), Colors.green, Icons.check_circle_outline_rounded, width: 270),
                      _statCard("Rejected / Action Required", data.rejectedCount.toString(), Colors.red, Icons.cancel_outlined, width: 270),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // Updated StatCard with fixed width for grid behavior
  Widget _statCard(String label, String value, Color color, IconData icon, {double? width}) {
    return Container(
      width: width,
      padding: const EdgeInsets.all(28), // More internal breathing room
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: color, size: 28),
              ),
              // Subtle trend indicator (aesthetic only)
              Icon(Icons.trending_up, color: Colors.grey.shade300, size: 20),
            ],
          ),
          const SizedBox(height: 24),
          Text(
            value,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 36, 
              color: const Color(0xFF1E293B), 
              fontWeight: FontWeight.w800,
              letterSpacing: -1
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label.toUpperCase(),
            style: GoogleFonts.plusJakartaSans(
              fontSize: 11, 
              color: Colors.grey.shade500,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.1
            ),
          ),
        ],
      ),
    );
  }
}