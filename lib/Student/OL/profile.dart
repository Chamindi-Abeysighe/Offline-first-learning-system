import 'package:flutter/material.dart';
import 'package:flutter_application_1/Student/database_helper.dart';

class ProfilePage extends StatelessWidget {
  final Map<String, dynamic> userData;

  const ProfilePage({super.key, required this.userData});

  @override
  Widget build(BuildContext context) {
    const navy = Color(0xFF1A237E);
    
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: const Text("Student Profile"), 
        backgroundColor: navy, 
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: Column(
        children: [
          // Header Section
          Container(
            width: double.infinity,
            decoration: const BoxDecoration(
              color: navy,
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(30),
                bottomRight: Radius.circular(30),
              ),
            ),
            padding: const EdgeInsets.only(bottom: 40, top: 20),
            child: Column(
              children: [
                const CircleAvatar(
                  radius: 50,
                  backgroundColor: Colors.white24,
                  child: Icon(Icons.person, size: 50, color: Colors.white),
                ),
                const SizedBox(height: 16),
                Text(
                  userData['name'] ?? "Student",
                  style: const TextStyle(
                    color: Colors.white, 
                    fontSize: 22, 
                    fontWeight: FontWeight.bold
                  ),
                ),
              ],
            ),
          ),

          // Info Section
          Padding(
            padding: const EdgeInsets.all(25.0),
            child: Column(
              children: [
                _infoRow(Icons.school_outlined, "Exam Level", userData['level']),
                _infoRow(Icons.language_rounded, "Language", userData['lang']),
                const SizedBox(height: 40),
                
                // Reset Button
                SizedBox(
                  width: double.infinity,
                  height: 55,
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red.shade50,
                      foregroundColor: Colors.red.shade900,
                      elevation: 0,
                      side: BorderSide(color: Colors.red.shade200),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15)
                      ),
                    ),
                    onPressed: () => _confirmReset(context),
                    icon: const Icon(Icons.delete_forever),
                    label: const Text(
                      "RESET ALL DATA", 
                      style: TextStyle(fontWeight: FontWeight.bold)
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  "Warning: This action cannot be undone.",
                  style: TextStyle(color: Colors.grey, fontSize: 12),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _infoRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 15),
      child: Row(
        children: [
          Icon(icon, color: Colors.blueGrey, size: 22),
          const SizedBox(width: 15),
          Text(label, style: const TextStyle(color: Colors.blueGrey, fontSize: 16)),
          const Spacer(),
          Text(
            value, 
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)
          ),
        ],
      ),
    );
  }

  void _confirmReset(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: false, // User must choose an option
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text("Clear Everything?"),
        content: const Text(
          "All your progress, bookmarks, and settings will be deleted locally. You will need to set up the app again."
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext), 
            child: const Text("Cancel", style: TextStyle(color: Colors.grey))
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))
            ),
            onPressed: () async {
              // 1. Wipe SQLite data
              await DBHelper().fullReset();
              
              if (!context.mounted) return;

              // 2. Clear all navigation and go to UserTypePage
              // Note: Ensure '/userType' is defined in your main.dart routes
              Navigator.pushNamedAndRemoveUntil(
                context, 
                '/userType', 
                (route) => false
              );
            }, 
            child: const Text("Yes, Reset", style: TextStyle(color: Colors.white))
          ),
        ],
      ),
    );
  }
}