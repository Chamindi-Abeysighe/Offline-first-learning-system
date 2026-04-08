import 'package:flutter/material.dart';
import 'package:flutter_application_1/Student/AL/exam_papers_al.dart';
import 'package:flutter_application_1/Student/AL/lessons_AL.dart';
import 'package:flutter_application_1/Student/AL/quiz_hub_al.dart';
import 'package:flutter_application_1/Student/OL/profile.dart'; 
import 'package:flutter_application_1/Student/database_helper.dart';

class DashboardALPage extends StatefulWidget {
  final String studentName;
  final String lang;
  final int userId;
  final List<String> selectedSubjects;

  const DashboardALPage({
    super.key,
    required this.studentName,
    required this.lang,
    required this.userId,
    required this.selectedSubjects, required String name,
  });

  @override
  State<DashboardALPage> createState() => _DashboardALPageState();
}

class _DashboardALPageState extends State<DashboardALPage> {
  late String lang;
  List<String> selectedSubjects = [];
  int _currentIndex = 0;

  final Color primaryNavy = const Color(0xFF1A237E);
  final Color accentOrange = const Color(0xFFFF9800);
  final Color backgroundGray = const Color(0xFFF8F9FA);

  // A/L Mandatory/General Subjects
  final Map<String, String> generalSubjectsMap = {
    "General English": "සාමාන්‍ය ඉංග්‍රීසි",
    "GIT": "සාමාන්‍ය තොරතුරු තාක්ෂණය",
    "Common General Test": "පොදු සාමාන්‍ය පරීක්ෂණය",
  };

  // Stream-to-Subject Mapping for Translation
  final Map<String, String> alSubjectTranslations = {
    "Combined Mathematics": "සංයුක්ත ගණිතය",
    "Physics": "භෞතික විද්‍යාව",
    "Chemistry": "රසායන විද්‍යාව",
    "Biology": "ජීව විද්‍යාව",
    "Agricultural Science": "කෘෂිකර්ම විද්‍යාව",
    "Accounting": "ගිණුම්කරණය",
    "Business Studies": "ව්‍යාපාර අධ්‍යයනය",
    "Economics": "ආර්ථික විද්‍යාව",
    "ICT": "තොරතුරු තාක්ෂණය",
    "Engineering Technology": "ඉංජිනේරු තාක්ෂණවේදය",
    "Biosystems Technology": "ජෛව පද්ධති තාක්ෂණවේදය",
    "Science for Technology": "තාක්ෂණවේදය සඳහා විද්‍යාව",
    "Political Science": "දේශපාලන විද්‍යාව",
    "History": "ඉතිහාසය",
    "Geography": "භූගෝල විද්‍යාව",
    "Logic": "තර්ක ශාස්ත්‍රය",
    "Sinhala": "සිංහල",
  };

  @override
  void initState() {
    super.initState();
    lang = widget.lang;
    _loadSelectedSubjects();
  }

  Future<void> _loadSelectedSubjects() async {
    final subjects = await DBHelper().getSelectedSubjects(widget.userId);
    if (mounted) {
      setState(() {
        selectedSubjects = subjects;
      });
    }
  }
// Define pages as a list of widgets to be used in IndexedStack
  List<Widget> get _pages => [
          _buildHomeContent(),
          LessonHubAL(
            lang: lang, 
            selectedSubjects: selectedSubjects, 
            userId: widget.userId,
          ),
        QuizHubALpage( 
            lang: lang, 
            selectedSubjects: selectedSubjects, 
            userId: widget.userId, subjects: [],
          ),
          ExamsAndModelPapersAL(
            lang: lang, 
            selectedSubjects: selectedSubjects, 
            userId: widget.userId, subjects: [],
          ),
        ];

  String translate(String text) {
    if (lang == "English") return text;
    if (generalSubjectsMap.containsKey(text)) return generalSubjectsMap[text]!;
    if (alSubjectTranslations.containsKey(text)) return alSubjectTranslations[text]!;
    return text;
  }

  String t(String eng, String sin) => lang == "English" ? eng : sin;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundGray,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: primaryNavy,
        centerTitle: false,
        iconTheme: const IconThemeData(color: Colors.white),
        title: Text(t("A/L Dashboard", "උසස් පෙළ පුවරුව"),
            style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 20, color: Colors.white)),
        actions: [
          _langToggle(),
          IconButton(
            icon: const Icon(Icons.account_circle_outlined, color: Colors.white, size: 28),
            onPressed: () => _navigateToProfile(),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: IndexedStack(index: _currentIndex, children: _pages),
      bottomNavigationBar: _buildBottomNav(),
    );
  }

  // --- UI Components ---

  Widget _langToggle() {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.15),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          _langChoice("English", "EN"),
          _langChoice("Sinhala", "සිං"),
        ],
      ),
    );
  }

  Widget _langChoice(String targetLang, String label) {
    bool isSelected = lang == targetLang;
    return GestureDetector(
      onTap: () async {
        setState(() => lang = targetLang);
        await DBHelper().updateStudentProfile(id: widget.userId, lang: targetLang);
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        decoration: BoxDecoration(
          color: isSelected ? accentOrange : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(label, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12)),
      ),
    );
  }

  Widget _buildHomeContent() {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildMotivationalHeader(),
          const SizedBox(height: 25),
          _buildSectionHeader(t("General Subjects", "පොදු විෂයන්")),
          _buildGeneralSubjectsScroller(),
          const SizedBox(height: 20),
          _buildSectionHeader(t("My Specialization", "මගේ විශේසීකරණ විෂයන්")),
          _buildSelectedSubjectsGrid(),
          const SizedBox(height: 40),
        ],
      ),
    );
  }

  Widget _buildMotivationalHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(25, 10, 25, 40),
      decoration: BoxDecoration(
        color: primaryNavy,
        borderRadius: const BorderRadius.only(bottomLeft: Radius.circular(40), bottomRight: Radius.circular(40)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text("${t('Welcome', 'ආයුබෝවන්')}, ${widget.studentName}",
              style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w900)),
          const SizedBox(height: 8),
          Text(t("Advanced Level (A/L) Path", "උසස් පෙළ අධ්‍යයන අංශය"),
              style: TextStyle(color: Colors.white.withOpacity(0.7), fontSize: 14)),
        ],
      ),
    );
  }

  Widget _buildGeneralSubjectsScroller() {
    return SizedBox(
      height: 110,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 18),
        children: generalSubjectsMap.keys.map((subject) {
          return Container(
            width: 140,
            margin: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(15),
              boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 10)],
            ),
            child: Center(
              child: Padding(
                padding: const EdgeInsets.all(8.0),
                child: Text(translate(subject), 
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildSelectedSubjectsGrid() {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 25),
      itemCount: selectedSubjects.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 1, mainAxisSpacing: 12, childAspectRatio: 4),
      itemBuilder: (context, index) {
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          decoration: BoxDecoration(
            color: Colors.white, 
            borderRadius: BorderRadius.circular(15),
            border: Border.all(color: Colors.blue.shade50)
          ),
          child: Row(
            children: [
              Icon(Icons.auto_stories, color: primaryNavy, size: 20),
              const SizedBox(width: 15),
              Text(translate(selectedSubjects[index]), 
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
            ],
          ),
        );
      },
    );
  }

  Widget _buildBottomNav() {
    return BottomNavigationBar(
      currentIndex: _currentIndex,
      onTap: (index) => setState(() => _currentIndex = index),
      selectedItemColor: primaryNavy,
      type: BottomNavigationBarType.fixed,
      items: [
        BottomNavigationBarItem(icon: const Icon(Icons.dashboard_rounded), label: t("Home", "මුල")),
        BottomNavigationBarItem(icon: const Icon(Icons.menu_book_rounded), label: t("Lessons", "පාඩම්")),
        BottomNavigationBarItem(icon: const Icon(Icons.quiz_rounded), label: t("Quiz", "ප්‍රශ්න")),
        BottomNavigationBarItem(icon: const Icon(Icons.assignment_rounded), label: t("Papers", "ප්‍රශ්න පත්‍ර")),
      ],
    );
  }

  void _navigateToProfile() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ProfilePage(
          userData: {
            'id': widget.userId,
            'name': widget.studentName,
            'level': 'A/L',
            'lang': lang,
          },
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 10),
      child: Text(title, style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: primaryNavy)),
    );
  }
}