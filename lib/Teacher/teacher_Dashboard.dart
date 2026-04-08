import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_application_1/Teacher/teacher_history.dart';
import 'package:flutter_application_1/Teacher/teacher_upload_content.dart'; // Ensure this matches your filename
import 'package:google_fonts/google_fonts.dart';

class TeacherPortalRoot extends StatefulWidget {
  final int initialIndex;
  final String teacherId;

  const TeacherPortalRoot({
    super.key,
    required this.initialIndex,
    required this.teacherId,
  });

  @override
  State<TeacherPortalRoot> createState() => _TeacherPortalRootState();
}

class _TeacherPortalRootState extends State<TeacherPortalRoot> {
  late int _selectedIndex;

  @override
  void initState() {
    super.initState();
    _selectedIndex = widget.initialIndex;
  }

  // --- LOGOUT LOGIC ---
  Future<void> _logout(BuildContext context) async {
    await FirebaseAuth.instance.signOut();
    if (!mounted) return;
    Navigator.of(context).pushNamedAndRemoveUntil('/', (route) => false);
  }

  // Updated Page List to include Upload and History in first view
  List<Widget> _getPages() {
    return [
      _buildHomeDashboard(),
      UploadPage(teacherId: widget.teacherId), // New Core Tab
      HistoryPage(teacherId: widget.teacherId), // History in main view
      _buildProfilePage(),
    ];
  }

  void _onItemTapped(int index) {
    setState(() => _selectedIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    if (widget.teacherId.isEmpty) {
      return const Scaffold(body: Center(child: Text("Error: User Not Authenticated")));
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: SafeArea(
        child: IndexedStack(
          index: _selectedIndex,
          children: _getPages(),
        ),
      ),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 10)],
        ),
        child: BottomNavigationBar(
          currentIndex: _selectedIndex,
          onTap: _onItemTapped,
          selectedItemColor: const Color(0xFF1A237E),
          unselectedItemColor: Colors.grey,
          showUnselectedLabels: true,
          type: BottomNavigationBarType.fixed,
          items: const [
            BottomNavigationBarItem(icon: Icon(Icons.dashboard_rounded), label: 'Dashboard'),
            BottomNavigationBarItem(icon: Icon(Icons.cloud_upload_rounded), label: 'Upload'),
            BottomNavigationBarItem(icon: Icon(Icons.history_rounded), label: 'History'),
            BottomNavigationBarItem(icon: Icon(Icons.person_rounded), label: 'Profile'),
          ],
        ),
      ),
    );
  }

  Widget _buildHomeDashboard() {
    final uploadsRef = FirebaseFirestore.instance
        .collection('materials')
        .doc(widget.teacherId)
        .collection('uploads');

    final quizzesRef = FirebaseFirestore.instance
        .collection('quizzes')
        .doc(widget.teacherId)
        .collection('quizList');

    return StreamBuilder<QuerySnapshot>(
      stream: uploadsRef.snapshots(),
      builder: (context, materialsSnap) {
        return StreamBuilder<QuerySnapshot>(
          stream: quizzesRef.snapshots(),
          builder: (context, quizzesSnap) {
            if (materialsSnap.connectionState == ConnectionState.waiting || 
                quizzesSnap.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }

            final materialDocs = materialsSnap.data?.docs ?? [];
            final quizDocs = quizzesSnap.data?.docs ?? [];

            final totalCount = materialDocs.length + quizDocs.length;
            final lessonCount = materialDocs.where((d) => d['category'] == 'Lesson').length;
            final examCount = materialDocs.where((d) => d['category'] == 'Exam Paper').length;
            final modelCount = materialDocs.where((d) => d['category'] == 'Model Paper').length;
            final quizCount = quizDocs.length;

            return SingleChildScrollView(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("Welcome Back,", style: GoogleFonts.inter(fontSize: 16, color: Colors.blueGrey)),
                  Text("Teacher Dashboard", 
                    style: GoogleFonts.plusJakartaSans(fontSize: 28, fontWeight: FontWeight.bold, color: const Color(0xFF1E293B))),
                  
                  const SizedBox(height: 25),

                  // Impact Card
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(colors: [Color(0xFF1A237E), Color(0xFF3F51B5)]),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text("Total Resources Shared", style: TextStyle(color: Colors.white70)),
                        const SizedBox(height: 8),
                        Text("$totalCount", style: const TextStyle(color: Colors.white, fontSize: 36, fontWeight: FontWeight.bold)),
                        const Divider(color: Colors.white24, height: 30),
                        const Text(
                          "“Your teaching creates the future.”",
                          style: TextStyle(color: Colors.white, fontStyle: FontStyle.italic),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 32),
                  const Text("Upload Breakdown", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 16),

                  _buildStatCard("Lessons", lessonCount, Colors.teal, Icons.book),
                  _buildStatCard("Exam Papers", examCount, Colors.indigo, Icons.assignment),
                  _buildStatCard("Model Papers", modelCount, Colors.deepPurple, Icons.description),
                  _buildStatCard("Quizzes", quizCount, Colors.orange, Icons.quiz),

                  const SizedBox(height: 32),
                  const Text("Quick Actions", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 16),

                  Row(
                    children: [
                      _buildActionCard(
                        icon: Icons.cloud_upload_rounded,
                        title: "New Upload",
                        onTap: () => setState(() => _selectedIndex = 1), // Switch to Upload Tab
                      ),
                      const SizedBox(width: 16),
                      _buildActionCard(
                        icon: Icons.analytics_rounded,
                        title: "View History",
                        onTap: () => setState(() => _selectedIndex = 2), // Switch to History Tab
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  // --- Helper Widgets remain the same ---
  Widget _buildStatCard(String label, int count, Color color, IconData icon) {
    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: BorderSide(color: Colors.grey.shade200)),
      child: ListTile(
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
          child: Icon(icon, color: color),
        ),
        title: Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
        trailing: Text(count.toString(), style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: color)),
      ),
    );
  }

  Widget _buildActionCard({required IconData icon, required String title, required VoidCallback onTap}) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 24),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.grey.shade200),
          ),
          child: Column(
            children: [
              Icon(icon, size: 32, color: const Color(0xFF1A237E)),
              const SizedBox(height: 12),
              Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProfilePage() {
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        children: [
          const CircleAvatar(radius: 50, backgroundColor: Color(0xFF1A237E), child: Icon(Icons.person, size: 50, color: Colors.white)),
          const SizedBox(height: 20),
          const Text("Account Settings", style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
          const Spacer(),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () => _logout(context),
              icon: const Icon(Icons.logout),
              label: const Text("Sign Out"),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.redAccent,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}