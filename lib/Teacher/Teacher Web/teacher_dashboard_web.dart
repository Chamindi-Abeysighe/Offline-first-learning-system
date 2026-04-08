import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_application_1/Teacher/Teacher%20Web/teacher_history_web.dart';
import 'package:flutter_application_1/Teacher/Teacher%20Web/teacher_upload_content_web.dart';
import 'package:google_fonts/google_fonts.dart';


class TeacherPortalRootWeb extends StatefulWidget {
  final int initialIndex;
  final String teacherId;

  const TeacherPortalRootWeb({
    super.key,
    required this.initialIndex,
    required this.teacherId,
  });

  @override
  State<TeacherPortalRootWeb> createState() => _TeacherPortalRootWebState();
}

class _TeacherPortalRootWebState extends State<TeacherPortalRootWeb> {
  late int _selectedIndex;

  @override
  void initState() {
    super.initState();
    _selectedIndex = widget.initialIndex;
  }

  Future<void> _logout(BuildContext context) async {
    await FirebaseAuth.instance.signOut();
    if (!mounted) return;
    Navigator.of(context).pushNamedAndRemoveUntil('/', (route) => false);
  }

  List<Widget> _getPages() {
    return [
      _buildHomeDashboard(),
      UploadWebPage(teacherId: widget.teacherId),
      HistoryWebPage(teacherId: widget.teacherId),
      _buildProfilePage(),
    ];
  }

  @override
  Widget build(BuildContext context) {
    if (widget.teacherId.isEmpty) {
      return const Scaffold(body: Center(child: Text("Error: User Not Authenticated")));
    }

    return LayoutBuilder(builder: (context, constraints) {
      bool isDesktop = constraints.maxWidth > 900;

      return Scaffold(
        backgroundColor: const Color(0xFFF8FAFC),
        // --- TOP NAVIGATION BAR FOR WEB ---
        appBar: isDesktop
            ? AppBar(
                backgroundColor: Colors.white,
                elevation: 0,
                toolbarHeight: 80,
                title: Row(
                  children: [
                    const SizedBox(width: 20),
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: const Color(0xFF1A237E),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(Icons.school_rounded, color: Colors.white, size: 28),
                    ),
                    const SizedBox(width: 16),
                    Text(
                      "TEACHER PORTAL",
                      style: GoogleFonts.plusJakartaSans(
                        fontWeight: FontWeight.w800,
                        fontSize: 20,
                        color: const Color(0xFF1A237E),
                        letterSpacing: 1.2,
                      ),
                    ),
                    const Spacer(),
                    _navItem(Icons.dashboard_rounded, "Dashboard", 0),
                    _navItem(Icons.cloud_upload_rounded, "Upload", 1),
                    _navItem(Icons.history_rounded, "History", 2),
                    _navItem(Icons.person_rounded, "Profile", 3),
                    const SizedBox(width: 20),
                  ],
                ),
                bottom: PreferredSize(
                  preferredSize: const Size.fromHeight(1),
                  child: Container(color: Colors.grey.shade100, height: 1),
                ),
              )
            : AppBar(
                backgroundColor: Colors.white,
                elevation: 0,
                title: Text("Portal", style: GoogleFonts.plusJakartaSans(color: const Color(0xFF1A237E), fontWeight: FontWeight.bold)),
              ),
        body: Center(
          child: Container(
            constraints: BoxConstraints(maxWidth: isDesktop ? 1200 : double.infinity),
            child: IndexedStack(
              index: _selectedIndex,
              children: _getPages(),
            ),
          ),
        ),
        // --- BOTTOM NAV FOR MOBILE ---
        bottomNavigationBar: isDesktop
            ? null
            : Container(
                decoration: const BoxDecoration(boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 10)]),
                child: BottomNavigationBar(
                  currentIndex: _selectedIndex,
                  onTap: (index) => setState(() => _selectedIndex = index),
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
    });
  }

  Widget _navItem(IconData icon, String label, int index) {
    bool isSelected = _selectedIndex == index;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: TextButton.icon(
        onPressed: () => setState(() => _selectedIndex = index),
        icon: Icon(icon, size: 20, color: isSelected ? const Color(0xFF1A237E) : Colors.blueGrey),
        label: Text(
          label,
          style: GoogleFonts.inter(
            fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
            color: isSelected ? const Color(0xFF1A237E) : Colors.blueGrey,
          ),
        ),
        style: TextButton.styleFrom(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
          backgroundColor: isSelected ? const Color(0xFF1A237E).withOpacity(0.08) : Colors.transparent,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      ),
    );
  }

  Widget _buildHomeDashboard() {
    final uploadsRef = FirebaseFirestore.instance.collection('materials').doc(widget.teacherId).collection('uploads');
    final quizzesRef = FirebaseFirestore.instance.collection('quizzes').doc(widget.teacherId).collection('quizList');

    return StreamBuilder<QuerySnapshot>(
      stream: uploadsRef.snapshots(),
      builder: (context, materialsSnap) {
        return StreamBuilder<QuerySnapshot>(
          stream: quizzesRef.snapshots(),
          builder: (context, quizzesSnap) {
            if (materialsSnap.connectionState == ConnectionState.waiting || quizzesSnap.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }

            final materialDocs = materialsSnap.data?.docs ?? [];
            final quizDocs = quizzesSnap.data?.docs ?? [];
            final totalCount = materialDocs.length + quizDocs.length;

            return SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 48),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("Welcome Back,", style: GoogleFonts.inter(fontSize: 16, color: Colors.blueGrey)),
                  Text("Teacher Dashboard", style: GoogleFonts.plusJakartaSans(fontSize: 32, fontWeight: FontWeight.w800, color: const Color(0xFF1E293B))),
                  const SizedBox(height: 40),
                  // Impact Card
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(40),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(colors: [Color(0xFF1E293B), Color(0xFF334155)]),
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text("TOTAL RESOURCES SHARED", style: TextStyle(color: Colors.white60, fontWeight: FontWeight.bold, fontSize: 12)),
                              const SizedBox(height: 12),
                              Text("$totalCount", style: const TextStyle(color: Colors.white, fontSize: 48, fontWeight: FontWeight.w900)),
                              const SizedBox(height: 12),
                              const Text("“Your teaching creates the future.”", style: TextStyle(color: Colors.white70, fontStyle: FontStyle.italic, fontSize: 16)),
                            ],
                          ),
                        ),
                        const Icon(Icons.auto_awesome_motion_rounded, size: 80, color: Colors.white10),
                      ],
                    ),
                  ),
                  const SizedBox(height: 48),
                  GridView.count(
                    crossAxisCount: MediaQuery.of(context).size.width > 900 ? 4 : 1,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisSpacing: 20,
                    mainAxisSpacing: 20,
                    childAspectRatio: 2.5,
                    children: [
                      _buildStatCard("Lessons", materialDocs.where((d) => d['category'] == 'Lesson').length, Colors.teal, Icons.book),
                      _buildStatCard("Exam Papers", materialDocs.where((d) => d['category'] == 'Exam Paper').length, Colors.indigo, Icons.assignment),
                      _buildStatCard("Model Papers", materialDocs.where((d) => d['category'] == 'Model Paper').length, Colors.deepPurple, Icons.description),
                      _buildStatCard("Quizzes", quizDocs.length, Colors.orange, Icons.quiz),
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

  Widget _buildStatCard(String label, int count, Color color, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: Colors.grey.shade200)),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(12)),
            child: Icon(icon, color: color, size: 24),
          ),
          const SizedBox(width: 16),
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: GoogleFonts.inter(fontSize: 14, color: Colors.blueGrey)),
              Text(count.toString(), style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            ],
          )
        ],
      ),
    );
  }

  Widget _buildProfilePage() {
    return StreamBuilder<DocumentSnapshot>(
      stream: FirebaseFirestore.instance.collection('teachers').doc(widget.teacherId).snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
        
        final data = snapshot.data?.data() as Map<String, dynamic>? ?? {};
        final String name = "${data['firstName'] ?? 'Teacher'} ${data['lastName'] ?? ''}";
        final String school = data['school'] ?? 'Not Specified';
        final String email = data['email'] ?? 'Not Specified';

        return Center(
          child: Container(
            width: 450,
            padding: const EdgeInsets.all(40),
            child: Column(
              children: [
                CircleAvatar(
                  radius: 60,
                  backgroundColor: const Color(0xFF1A237E),
                  child: Text(name[0].toUpperCase(), style: const TextStyle(fontSize: 40, color: Colors.white, fontWeight: FontWeight.bold)),
                ),
                const SizedBox(height: 24),
                Text(name, style: GoogleFonts.plusJakartaSans(fontSize: 28, fontWeight: FontWeight.bold)),
                Text(email, style: const TextStyle(color: Colors.blueGrey)),
                const SizedBox(height: 32),
                const Divider(),
                _profileRow(Icons.school_outlined, "Institution", school),
                _profileRow(Icons.badge_outlined, "ID", widget.teacherId),
                const Spacer(),
                SizedBox(
                  width: double.infinity,
                  height: 55,
                  child: ElevatedButton.icon(
                    onPressed: () => _logout(context),
                    icon: const Icon(Icons.logout),
                    label: const Text("Sign Out"),
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent, foregroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _profileRow(IconData icon, String label, String value) {
    return ListTile(
      leading: Icon(icon, color: const Color(0xFF1A237E)),
      title: Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
      subtitle: Text(value, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black87)),
    );
  }
}