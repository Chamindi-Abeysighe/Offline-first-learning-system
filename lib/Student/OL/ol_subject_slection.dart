import 'package:flutter/material.dart';
import 'package:flutter_application_1/Student/OL/dashboard_ol.dart';
import 'package:flutter_application_1/Student/database_helper.dart';

class SubjectSelectionOL extends StatefulWidget {
  final String studentName;
  final int userId;

  const SubjectSelectionOL({
    super.key,
    required this.studentName,
    required this.userId,
    required Color accentColor, // Kept for constructor compatibility
  });

  @override
  State<SubjectSelectionOL> createState() => _SubjectSelectionOLState();
}

class _SubjectSelectionOLState extends State<SubjectSelectionOL> {
  final DBHelper _dbHelper = DBHelper();
  
  // Theme Colors - Consistent with your HCI goals
  final Color primaryNavy = const Color(0xFF1A237E);
  final Color accentSky = const Color.fromARGB(255, 149, 221, 255);
  final Color bgSlate = const Color(0xFFF8FAFC);

  String lang = "English";

  final Map<String, String> mainSubjectsMap = {
    "Mathematics": "ගණිතය", "Science": "විද්‍යාව", "History": "ඉතිහාසය",
    "English": "ඉංග්‍රීසි", "Sinhala": "සිංහල", "Religion": "ධර්මය",
  };

  final Map<String, Map<String, String>> basketSubjectsMap = {
    "Basket 1": {
      "ICT": "තොරතුරු තාක්ෂණය", "Geography": "භූගෝලය", "Citizenship": "පුරවැසිකම",
      "Commerce": "ව්‍යාපාරය", "Entrepreneurship": "ව්‍යවසාය",
    },
    "Basket 2": {
      "Music": "සංගීතය", "Art": "කලා", "Dancing": "නර්තනය",
      "Drama": "නාට්‍ය", "Literature": "සාහිත්‍යය",
    },
    "Basket 3": {
      "Health": "සෞඛ්‍යය", "Agriculture": "කෘෂිකර්මය", "Media": "මාධ්‍යය",
      "Design": "නිර්මාණය", "Home Economics": "ගෘහ ආර්ථිකය",
    }
  };

  Map<String, String?> selectedBaskets = {
    "Basket 1": null, "Basket 2": null, "Basket 3": null,
  };

  bool _isSaving = false;

  String _t(String eng, String sin) => lang == "English" ? eng : sin;
  List<String> get mainSubjects => mainSubjectsMap.keys.toList();

  String translateSubject(String subject) {
    if (mainSubjectsMap.containsKey(subject)) {
      return lang == "English" ? subject : mainSubjectsMap[subject]!;
    }
    for (var basket in basketSubjectsMap.values) {
      if (basket.containsKey(subject)) {
        return lang == "English" ? subject : basket[subject]!;
      }
    }
    return subject;
  }

  @override
  void initState() {
    super.initState();
    _loadUserSelection();
  }

  Future<void> _loadUserSelection() async {
    // Fetch saved subjects for this specific user
    List<String> savedSubjects = await _dbHelper.getSelectedSubjects(widget.userId);

    if (savedSubjects.isNotEmpty) {
      setState(() {
        for (var basketKey in selectedBaskets.keys) {
          // Check if any of the saved subjects belong to this specific basket
          for (var subject in savedSubjects) {
            if (basketSubjectsMap[basketKey]!.containsKey(subject)) {
              selectedBaskets[basketKey] = subject;
              break;
            }
          }
        }
      });
    }
  }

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
                  _sectionHeader(_t("Mandatory Core", "අනිවාර්ය විෂයන්")),
                  const SizedBox(height: 16),
                  _buildMainSubjectsGrid(),
                  const SizedBox(height: 32),
                  _sectionHeader(_t("Elective Baskets", "කාණ්ඩ විෂයන්")),
                  const SizedBox(height: 8),
                  Text(
                    _t("Please choose one subject per basket", "සෑම කාණ්ඩයකින්ම එක බැගින් තෝරන්න"),
                    style: TextStyle(color: Colors.blueGrey.shade400, fontSize: 13),
                  ),
                  const SizedBox(height: 20),
                  ...basketSubjectsMap.keys.map((key) => _buildBasketDropdown(key)).toList(),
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
        borderRadius: const BorderRadius.only(bottomLeft: Radius.circular(32), bottomRight: Radius.circular(32)),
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

  Widget _buildMainSubjectsGrid() {
    return GridView.builder(
      shrinkWrap: true,
      padding: EdgeInsets.zero,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2, crossAxisSpacing: 12, mainAxisSpacing: 12, childAspectRatio: 3,
      ),
      itemCount: mainSubjects.length,
      itemBuilder: (context, index) {
        return Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.blueGrey.shade50),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.check_circle, color: Colors.green.shade400, size: 14),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  translateSubject(mainSubjects[index]),
                  style: TextStyle(fontWeight: FontWeight.w600, color: primaryNavy.withOpacity(0.7), fontSize: 13),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        );
      }
    );
  }

  Widget _buildBasketDropdown(String basketKey) {
    List<String> options = basketSubjectsMap[basketKey]!.keys.toList();
    bool hasSelection = selectedBaskets[basketKey] != null;
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.symmetric(horizontal: 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: hasSelection ? accentSky : Colors.grey.shade200, width: 2),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: selectedBaskets[basketKey],
          hint: Text(_t("Choose Subject", "විෂය තෝරන්න"),
              style: TextStyle(color: Colors.blueGrey.shade300, fontSize: 15)),
          isExpanded: true,
          items: options.map((val) => DropdownMenuItem(
            value: val,
            child: Text(translateSubject(val), style: TextStyle(color: primaryNavy, fontWeight: FontWeight.w600)),
          )).toList(),
          onChanged: (val) => setState(() => selectedBaskets[basketKey] = val),
        ),
      ),
    );
  }

  Widget _buildSaveButton() {
    return SizedBox(
      width: double.infinity,
      height: 60,
      child: ElevatedButton(
        onPressed: _isSaving ? null : _handleSave,
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryNavy,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        ),
        child: _isSaving
            ? const SizedBox(height: 24, width: 24, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
            : Text(_t("FINISH SETUP", "සැකසුම අවසන් කරන්න"), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
      ),
    );
  }

  Future<void> _handleSave() async {
    if (selectedBaskets.values.contains(null)) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(_t("Please select all 3 baskets", "කාණ්ඩ 3ම තෝරන්න")), backgroundColor: Colors.redAccent),
      );
      return;
    }

    setState(() => _isSaving = true);
    try {
      // Collect all subjects (6 Main + 3 Selected)
      List<String> finalSelection = [...mainSubjects];
      for (var val in selectedBaskets.values) {
        if (val != null) finalSelection.add(val);
      }
      await _dbHelper.onFinishSetup(widget.userId, finalSelection);
      // 1. Save to SQLite
      //await _dbHelper.saveSelectedSubjects(widget.userId, finalSelection);
      // 2. Update language preference
      await _dbHelper.updateStudentProfile(id: widget.userId, lang: lang);

      if (!mounted) return;
      
      // 3. Move to Dashboard
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(
          builder: (context) => DashboardOLPage(
            studentName: widget.studentName,
            lang: lang,
            userId: widget.userId,
            selectedSubjects: finalSelection,
            name: widget.studentName,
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