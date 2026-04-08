import 'package:flutter/material.dart';
import 'package:flutter_application_1/Student/student_login.dart';
import 'package:flutter_application_1/Teacher/teacher_login_mobile.dart';
import 'package:flutter_application_1/Student/database_helper.dart'; // Add this

class UserTypePage extends StatelessWidget {
  const UserTypePage({super.key});

  final Color primaryNavy = const Color(0xFF1A237E); 
  final Color bgSlate = const Color(0xFFF8FAFC);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgSlate,
      body: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.auto_stories_rounded, size: 64, color: Color(0xFF1E293B)),
              const SizedBox(height: 24),
              Text(
                "Welcome to Edu Come",
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w800,
                  color: primaryNavy,
                  letterSpacing: -0.5,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                "Are you a...",
                style: TextStyle(
                  fontSize: 18,
                  color: Colors.blueGrey.shade500,
                  fontWeight: FontWeight.w400,
                ),
              ),
              const SizedBox(height: 48),

              // Student Button - Now with async logic
              _buildModernButton(
                context,
                label: "Student",
                icon: Icons.person_outline_rounded,
                onTap: () async {
                  // 1. Check if a student already exists to get their ID
                  // 2. If not, create a new entry
                  final db = DBHelper();
                  var existing = await db.getStudent();
                  int id;
                  
                  if (existing != null) {
                    id = existing['id'];
                  } else {
                    id = await db.saveUserType('Student');
                  }

                  if (context.mounted) {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => StudentLoginPage(userId: id)),
                    );
                  }
                },
              ),
              
              const SizedBox(height: 16),

              // Teacher Button
              _buildModernButton(
                context,
                label: "Teacher",
                icon: Icons.school_outlined,
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const TeacherLoginPage()),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Updated helper to take a VoidCallback instead of a Widget
  Widget _buildModernButton(
    BuildContext context, {
    required String label,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return SizedBox(
      width: double.infinity,
      height: 60,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryNavy,
          foregroundColor: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        ),
        onPressed: onTap,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 22),
            const SizedBox(width: 12),
            Text(
              label,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }
}