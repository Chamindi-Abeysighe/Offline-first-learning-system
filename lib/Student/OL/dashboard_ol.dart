import 'package:flutter/material.dart';
import 'package:flutter_application_1/Student/OL/exam_papers_ol.dart';
import 'package:flutter_application_1/Student/OL/lessons_ol.dart';
import 'package:flutter_application_1/Student/OL/profile.dart';
import 'package:flutter_application_1/Student/OL/quiz_hub_ol.dart';
import 'package:flutter_application_1/Student/database_helper.dart';

class DashboardOLPage extends StatefulWidget {
  final String studentName;
  final String lang;
  final int userId;

  const DashboardOLPage({
    super.key,
    required this.studentName,
    required this.lang,
    required this.userId, required List<String> selectedSubjects, required String name,
  });

  @override
  State<DashboardOLPage> createState() => _DashboardOLPageState();
}

class _DashboardOLPageState extends State<DashboardOLPage> {
  late String lang;
  List<String> selectedSubjects = [];
  int _currentIndex = 0;

  final Color primaryNavy = const Color(0xFF1A237E);
  final Color accentOrange = const Color(0xFFFF9800);
  final Color backgroundGray = const Color(0xFFF8F9FA);

  final Map<String, String> mainSubjectsMap = {
    "Mathematics": "ගණිතය",
    "Science": "විද්‍යාව",
    "History": "ඉතිහාසය",
    "English": "ඉංග්‍රීසි",
    "Sinhala": "සිංහල",
    "Religion": "ධර්මය",
  };

  final Map<String, Map<String, String>> basketSubjectsMap = {
    "Basket 1": {"ICT": "තොරතුරු තාක්ෂණය", "Geography": "භූගෝලය", "Citizenship": "පුරවැසිකම", "Commerce": "ව්‍යාපාරය", "Entrepreneurship": "ව්‍යවසාය"},
    "Basket 2": {"Music": "සංගීතය", "Art": "කලා", "Dancing": "නර්තනය", "Drama": "නාට්‍ය", "Literature": "සාහිත්‍යය"},
    "Basket 3": {"Health": "සෞඛ්‍යය", "Agriculture": "කෘෂිකර්මය", "Media": "මාධ්‍යය", "Design": "නිර්මාණය", "Home Economics": "ගෘහ ආර්ථිකය"}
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
        LessonHubOL(
          lang: lang, 
          selectedSubjects: selectedSubjects, 
          userId: widget.userId,
        ),
       QuizHubPage(
          lang: lang, 
          selectedSubjects: selectedSubjects, 
          userId: widget.userId, subjects: [],
        ),
        ExamsAndModelPapersOL(
          lang: lang, 
          selectedSubjects: selectedSubjects, 
          userId: widget.userId, subjects: [],
        ),
      ];

  String translate(String text) {
    if (lang == "English") return text;
    if (mainSubjectsMap.containsKey(text)) return mainSubjectsMap[text]!;
    for (var basket in basketSubjectsMap.values) {
      if (basket.containsKey(text)) return basket[text]!;
    }
    return text;
  }

  @override
  Widget build(BuildContext context) {
    String t(String eng, String sin) => lang == "English" ? eng : sin;

    return Scaffold(
      backgroundColor: backgroundGray,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: primaryNavy,
        centerTitle: false,
        iconTheme: const IconThemeData(color: Colors.white),
        title: Text(t("My Learning", "මගේ ඉගෙනුම"), 
            style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 22, color: Colors.white)),
        actions: [
          _langToggle(),
          IconButton(
            icon: const Icon(Icons.account_circle_outlined, color: Colors.white, size: 28),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => ProfilePage(
                    userData: {
                      'id': widget.userId,
                      'name': widget.studentName,
                      'level': 'O/L',
                      'lang': lang,
                    },
                  ),
                ),
              );
            },
          ),
          const SizedBox(width: 8),
        ],
      ),
      drawer: _buildDrawer(),
      body: IndexedStack(index: _currentIndex, children: _pages),
      bottomNavigationBar: _buildBottomNav(),
    );
  }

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
    String t(String eng, String sin) => lang == "English" ? eng : sin;
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildMotivationalHeader(),
          const SizedBox(height: 25),
          _buildSectionHeader(t("Core Subjects", "මූලික විෂයන්")),
          _buildMainSubjectsScroller(),
          const SizedBox(height: 20),
          _buildSectionHeader(t("My Basket Subjects", "මගේ කාණ්ඩ විෂයන්")),
          _buildSelectedBasketGrid(),
          const SizedBox(height: 40),
        ],
      ),
    );
  }

  Widget _buildMotivationalHeader() {
    String t(String eng, String sin) => lang == "English" ? eng : sin;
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
          Text("${t('Hello', 'ආයුබෝවන්')},", 
              style: TextStyle(color: Colors.white.withOpacity(0.7), fontSize: 18)),
          const SizedBox(height: 4),
          Text("${widget.studentName}!", 
              style: const TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.w900)),
          const SizedBox(height: 15),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: Colors.white.withOpacity(0.1), borderRadius: BorderRadius.circular(15)),
            child: Row(
              children: [
                const Icon(Icons.stars, color: Colors.orange, size: 20),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(t("Ready to excel in your /Ls?", "විභාගයට සූදානම් වෙමුද?"), 
                      style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w500)),
                ),
              ],
            ),
          )
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 10),
      child: Text(title, style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: primaryNavy)),
    );
  }

  Widget _buildMainSubjectsScroller() {
    return SizedBox(
      height: 120,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 18),
        children: mainSubjectsMap.keys.map((subject) {
          return Container(
            width: 110,
            margin: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 10)],
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.menu_book_rounded, color: primaryNavy),
                const SizedBox(height: 8),
                Text(translate(subject), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildSelectedBasketGrid() {
    if (selectedSubjects.isEmpty) {
      return Padding(
        padding: const EdgeInsets.all(25),
        child: Text(t("No basket subjects selected.", "කාණ්ඩ විෂයන් තෝරා නැත.")),
      );
    }
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 25),
      itemCount: selectedSubjects.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2, crossAxisSpacing: 15, mainAxisSpacing: 15, childAspectRatio: 1.8),
      itemBuilder: (context, index) {
        return Container(
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(15)),
          child: Center(child: Text(translate(selectedSubjects[index]), style: const TextStyle(fontWeight: FontWeight.bold))),
        );
      },
    );
  }

  Widget _buildDrawer() {
    return Drawer(
      child: Column(
        children: [
          UserAccountsDrawerHeader(
            decoration: BoxDecoration(color: primaryNavy),
            accountName: Text(widget.studentName),
            accountEmail: Text(t("O/L Student", "සාමාන්‍ය පෙළ ශිෂ්‍යයා")),
          ),
          Expanded(
            child: ListView(
              children: basketSubjectsMap.entries.map((entry) {
                return ExpansionTile(
                  title: Text(entry.key),
                  children: entry.value.keys.map((subject) {
                    return CheckboxListTile(
                      title: Text(translate(subject)),
                      value: selectedSubjects.contains(subject),
                      onChanged: (bool? val) async {
                        setState(() {
                          val! ? selectedSubjects.add(subject) : selectedSubjects.remove(subject);
                        });
                        await DBHelper().saveSelectedSubjects(widget.userId, selectedSubjects);
                      },
                    );
                  }).toList(),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomNav() {
    return BottomNavigationBar(
      currentIndex: _currentIndex,
      onTap: (index) => setState(() => _currentIndex = index),
      selectedItemColor: primaryNavy,
      type: BottomNavigationBarType.fixed,
      items: [
        BottomNavigationBarItem(icon: const Icon(Icons.home), label: t("Home", "මුල")),
        BottomNavigationBarItem(icon: const Icon(Icons.book), label: t("Lessons", "පාඩම්")),
        BottomNavigationBarItem(icon: const Icon(Icons.quiz), label: t("Quiz", "ප්‍රශ්න")),
        BottomNavigationBarItem(icon: const Icon(Icons.description), label: t("Papers", "පත්තර")),
      ],
    );
  }

  String t(String eng, String sin) => lang == "English" ? eng : sin;
}