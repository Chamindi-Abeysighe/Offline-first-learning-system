import 'package:flutter/material.dart';
import 'package:flutter_application_1/Student/AL/dashboard_al.dart';
import 'package:flutter_application_1/Student/database_helper.dart';

class ALStreamSubjectSelectionPage extends StatefulWidget {
  final String studentName;
  final int userId;

  const ALStreamSubjectSelectionPage({
    super.key,
    required this.studentName,
    required this.userId,
    required Color accentColor, required String lang, // Kept for constructor compatibility
  });

  @override
  State<ALStreamSubjectSelectionPage> createState() => _ALStreamSubjectSelectionPageState();
}

class _ALStreamSubjectSelectionPageState extends State<ALStreamSubjectSelectionPage> {
  final DBHelper _dbHelper = DBHelper();
  
  // Theme Colors
  final Color primaryNavy = const Color(0xFF1A237E);
  final Color accentSky = const Color.fromARGB(255, 149, 221, 255);
  final Color bgSlate = const Color(0xFFF8FAFC);

  String lang = "English";
  String? selectedStream;
  List<String> selectedSubjects = [];
  bool _isSaving = false;

  // Bilingual helper
  String _t(String eng, String sin) => lang == "English" ? eng : sin;

  // A/L Streams and Subjects Data
  final Map<String, String> streamNames = {
    "Physical Science": "විද්‍යා අංශය (ගණිත)",
    "Biological Science": "ජීව විද්‍යා අංශය",
    "Commerce": "වාණිජ අංශය",
    "Technology": "තාක්ෂණවේද අංශය",
    "Arts": "කලා අංශය",
  };

  final Map<String, List<Map<String, String>>> subjectsByStream = {
    "Physical Science": [
      {"en": "Combined Mathematics", "si": "සංයුක්ත ගණිතය"},
      {"en": "Physics", "si": "භෞතික විද්‍යාව"},
      {"en": "Chemistry", "si": "රසායන විද්‍යාව"},
      {"en": "ICT", "si": "තොරතුරු තාක්ෂණය"},
    ],
    "Biological Science": [
      {"en": "Biology", "si": "ජීව විද්‍යාව"},
      {"en": "Chemistry", "si": "රසායන විද්‍යාව"},
      {"en": "Physics", "si": "භෞතික විද්‍යාව"},
      {"en": "Agricultural Science", "si": "කෘෂිකර්ම විද්‍යාව"},
    ],
    "Commerce": [
      {"en": "Accounting", "si": "ගිණුම්කරණය"},
      {"en": "Business Studies", "si": "ව්‍යාපාර අධ්‍යයනය"},
      {"en": "Economics", "si": "ආර්ථික විද්‍යාව"},
      {"en": "ICT", "si": "තොරතුරු තාක්ෂණය"},
    ],
    "Technology": [
      {"en": "Engineering Technology", "si": "ඉංජිනේරු තාක්ෂණවේදය"},
      {"en": "Biosystems Technology", "si": "ජෛව පද්ධති තාක්ෂණවේදය"},
      {"en": "Science for Technology", "si": "තාක්ෂණවේදය සඳහා විද්‍යාව"},
      {"en": "ICT", "si": "තොරතුරු තාක්ෂණය"},
    ],
    "Arts": [
      {"en": "Political Science", "si": "දේශපාලන විද්‍යාව"},
      {"en": "History", "si": "ඉතිහාසය"},
      {"en": "Geography", "si": "භූගෝල විද්‍යාව"},
      {"en": "Logic", "si": "තර්ක ශාස්ත්‍රය"},
      {"en": "Sinhala", "si": "සිංහල"},
    ],
  };

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgSlate,
      body: Column(
        children: [
          _buildHeader(),
          Expanded(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _sectionHeader(_t("Choose Your Stream", "අධ්‍යයන අංශය තෝරන්න")),
                  const SizedBox(height: 16),
                  _buildStreamSelector(),
                  
                  if (selectedStream != null) ...[
                    const SizedBox(height: 32),
                    _sectionHeader(_t("Select Subjects", "විෂයන් තෝරන්න")),
                    const SizedBox(height: 8),
                    Text(
                      _t("Please select at least 3 subjects", "අවම වශයෙන් විෂයන් 3ක් තෝරාගන්න"),
                      style: TextStyle(color: Colors.blueGrey.shade400, fontSize: 13),
                    ),
                    const SizedBox(height: 20),
                    _buildSubjectList(),
                  ],
                  
                  const SizedBox(height: 48),
                  _buildSaveButton(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.only(top: 60, left: 24, right: 24, bottom: 40),
      decoration: BoxDecoration(
        color: primaryNavy,
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(32), 
          bottomRight: Radius.circular(32)
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(_t("SETUP PROFILE", "පැතිකඩ සැකසීම"),
                  style: TextStyle(color: accentSky.withOpacity(0.8), fontSize: 12, fontWeight: FontWeight.bold, letterSpacing: 1.2)),
              _buildLangToggle(),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            _t("Academic Path", "අධ්‍යයන මාවත"),
            style: const TextStyle(color: Colors.white, fontSize: 30, fontWeight: FontWeight.w800),
          ),
          Text(
            _t("Advanced Level", "උසස් පෙළ"),
            style: TextStyle(color: accentSky, fontSize: 16, fontWeight: FontWeight.w500),
          ),
        ],
      ),
    );
  }

  Widget _buildLangToggle() {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(color: Colors.white.withOpacity(0.1), borderRadius: BorderRadius.circular(12)),
      child: Row(
        children: ["English", "Sinhala"].map((l) {
          bool isSel = lang == l;
          return GestureDetector(
            onTap: () => setState(() => lang = l),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: isSel ? Colors.white : Colors.transparent,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                l == "English" ? "EN" : "සිං",
                style: TextStyle(color: isSel ? primaryNavy : Colors.white, fontWeight: FontWeight.bold, fontSize: 12),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _sectionHeader(String title) {
    return Row(
      children: [
        Container(width: 4, height: 18, decoration: BoxDecoration(color: accentSky, borderRadius: BorderRadius.circular(2))),
        const SizedBox(width: 10),
        Text(title, style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: primaryNavy)),
      ],
    );
  }

  Widget _buildStreamSelector() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: selectedStream != null ? accentSky : Colors.grey.shade200, width: 2),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: selectedStream,
          hint: Text(_t("Select Stream", "අංශය තෝරන්න"), style: TextStyle(color: Colors.blueGrey.shade300)),
          isExpanded: true,
          items: streamNames.keys.map((s) => DropdownMenuItem(
            value: s,
            child: Text(lang == "English" ? s : streamNames[s]!, style: TextStyle(color: primaryNavy, fontWeight: FontWeight.w600)),
          )).toList(),
          onChanged: (val) => setState(() {
            selectedStream = val;
            selectedSubjects.clear();
          }),
        ),
      ),
    );
  }

  Widget _buildSubjectList() {
    final subjects = subjectsByStream[selectedStream!]!;
    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: subjects.length,
      itemBuilder: (context, index) {
        final sub = subjects[index];
        bool isSelected = selectedSubjects.contains(sub['en']);
        return GestureDetector(
          onTap: () {
            setState(() {
              if (isSelected) {
                selectedSubjects.remove(sub['en']);
              } else {
                selectedSubjects.add(sub['en']!);
              }
            });
          },
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: isSelected ? primaryNavy : Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: isSelected ? primaryNavy : Colors.grey.shade200, width: 2),
              boxShadow: isSelected ? [BoxShadow(color: primaryNavy.withOpacity(0.2), blurRadius: 8, offset: const Offset(0, 4))] : [],
            ),
            child: Row(
              children: [
                Icon(isSelected ? Icons.check_circle : Icons.circle_outlined, color: isSelected ? Colors.white : Colors.grey),
                const SizedBox(width: 16),
                Text(
                  lang == "English" ? sub['en']! : sub['si']!,
                  style: TextStyle(
                    color: isSelected ? Colors.white : primaryNavy, 
                    fontWeight: FontWeight.bold,
                    fontSize: 15
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildSaveButton() {
    bool canSave = selectedStream != null && selectedSubjects.length >= 3;
    return SizedBox(
      width: double.infinity,
      height: 60,
      child: ElevatedButton(
        onPressed: (_isSaving || !canSave) ? null : _handleSave,
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryNavy,
          foregroundColor: Colors.white,
          disabledBackgroundColor: Colors.grey.shade300,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          elevation: 0,
        ),
        child: _isSaving
            ? const SizedBox(height: 24, width: 24, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
            : Text(_t("FINISH SETUP", "සැකසුම අවසන් කරන්න"), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
      ),
    );
  }

  Future<void> _handleSave() async {
    setState(() => _isSaving = true);
    try {
      await _dbHelper.saveSelectedSubjects(widget.userId, selectedSubjects);
      await _dbHelper.updateStudentProfile(
        id: widget.userId, 
        lang: lang, 
        isSetupComplete: 1
      );

      if (!mounted) return;
      
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(
          builder: (context) => DashboardALPage(
            studentName: widget.studentName,
            lang: lang,
            userId: widget.userId,
            selectedSubjects: selectedSubjects, name: '',
          ),
        ),
        (route) => false,
      );
    } catch (e) {
      if (mounted) {
        setState(() => _isSaving = false);
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Error: $e")));
      }
    }
  }
}