import 'package:flutter/material.dart';
import 'package:flutter_application_1/Student/AL/stream_selection.dart';
import 'package:flutter_application_1/Student/OL/ol_subject_slection.dart';
import 'package:flutter_application_1/Student/database_helper.dart';

class StudentLoginPage extends StatefulWidget {
  final int userId; 

  const StudentLoginPage({super.key, required this.userId});

  @override
  State<StudentLoginPage> createState() => _StudentLoginPageState();
}

class _StudentLoginPageState extends State<StudentLoginPage> {
  String examLevel = 'O/L';
  String selectedLang = 'English';
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _ageController = TextEditingController();

  bool _isProcessing = false;
  bool _isCheckingUser = true;

  @override
  void initState() {
    super.initState();
    _checkExistingStudent();
  }

  Future<void> _checkExistingStudent() async {
    final student = await DBHelper().getStudent();

    if (student != null) {
      // If they finished everything, jump to Dashboard
      if (student['isSetupComplete'] == 1) {
        _navigateToNext(
          student['name'] ?? "Student", 
          student['level'] ?? "O/L", 
          student['lang'] ?? "English", 
          student['id']
        );
      } else {
        // If they started but didn't finish, fill in their name for them
        setState(() {
          _nameController.text = student['name'] ?? "";
          examLevel = student['level'] ?? "O/L";
          selectedLang = student['lang'] ?? "English";
          _isCheckingUser = false;
        });
      }
    } else {
      if (mounted) setState(() => _isCheckingUser = false);
    }
  }

  Future<void> _handleLogin() async {
    if (_isProcessing) return;

    final name = _nameController.text.trim();
    final ageText = _ageController.text.trim();

    if (name.isEmpty || ageText.isEmpty) {
      _showSnackBar(selectedLang == "English" ? "Please fill all fields" : "කරුණාකර සියලු විස්තර පුරවන්න");
      return;
    }

    setState(() => _isProcessing = true);

    try {
      final db = DBHelper();
      
      // 1. CREATE the student and get the REAL ID from the database
      // This ensures we aren't using "0" anymore
      int realId = await db.saveUserType('Student');

      // 2. NOW update that specific record with the name and level
      await db.updateStudentProfile(
        id: realId,
        name: name,
        level: examLevel,
        lang: selectedLang,
        isSetupComplete: 0, // Still 0 because subject selection is next
      );

      if (!mounted) return;
      
      // 3. Pass the REAL ID to the next page
      _navigateToNext(name, examLevel, selectedLang, realId);
      
    } catch (e) {
      setState(() => _isProcessing = false);
      _showSnackBar("Database Error: $e");
    }
  }
  void _navigateToNext(String name, String level, String lang, int userId) {
    if (level == 'A/L') {
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(
          builder: (_) => ALStreamSubjectSelectionPage(
            studentName: name,
            accentColor: const Color(0xFF1A237E),
            lang: lang,
            userId: userId,
          ),
        ),
        (route) => false,
      );
    } else {
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(
          builder: (_) => SubjectSelectionOL(
            studentName: name,
            accentColor: const Color(0xFF1A237E),
            userId: userId,
          ),
        ),
        (route) => false,
      );
    }
  }

  void _showSnackBar(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), behavior: SnackBarBehavior.floating),
    );
  }

  @override
  Widget build(BuildContext context) {
    const navy = Color(0xFF1A237E);

    if (_isCheckingUser) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator(color: navy)),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Header Section
            Container(
              padding: const EdgeInsets.fromLTRB(25, 80, 25, 40),
              decoration: const BoxDecoration(
                color: navy,
                borderRadius: BorderRadius.only(bottomLeft: Radius.circular(40)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.school_rounded, size: 60, color: Colors.white),
                  const SizedBox(height: 20),
                  Text(
                    selectedLang == "English" ? "Welcome Student" : "ශිෂ්‍යයා සාදරයෙන් පිළිගනිමු",
                    style: const TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold),
                  ),
                  Text(
                    selectedLang == "English" ? "Let's set up your profile" : "ඔබේ පැතිකඩ සකසමු",
                    style: const TextStyle(color: Colors.white70, fontSize: 16),
                  ),
                ],
              ),
            ),
            
            Padding(
              padding: const EdgeInsets.all(25),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Language Toggle Row
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(selectedLang == "English" ? "Language" : "භාෂාව", 
                        style: const TextStyle(fontWeight: FontWeight.bold, color: navy)),
                      DropdownButton<String>(
                        value: selectedLang,
                        items: ['English', 'Sinhala'].map((String value) {
                          return DropdownMenuItem<String>(value: value, child: Text(value));
                        }).toList(),
                        onChanged: (val) => setState(() => selectedLang = val!),
                      ),
                    ],
                  ),
                  const Divider(),
                  const SizedBox(height: 20),
                  
                  // Name Field
                  TextField(
                    controller: _nameController,
                    textCapitalization: TextCapitalization.words,
                    decoration: InputDecoration(
                      labelText: selectedLang == "English" ? "Full Name" : "සම්පූර්ණ නම",
                      prefixIcon: const Icon(Icons.person_outline, color: navy),
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(15)),
                    ),
                  ),
                  const SizedBox(height: 20),
                  
                  // Age Field
                  TextField(
                    controller: _ageController,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: selectedLang == "English" ? "Age" : "වයස",
                      prefixIcon: const Icon(Icons.cake_outlined, color: navy),
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(15)),
                    ),
                  ),
                  const SizedBox(height: 25),
                  
                  // Level Selection
                  Text(
                    selectedLang == "English" ? "Select Exam Level" : "විභාග මට්ටම තෝරන්න",
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: navy),
                  ),
                  const SizedBox(height: 12),
                  SegmentedButton<String>(
                    style: SegmentedButton.styleFrom(
                      selectedBackgroundColor: navy,
                      selectedForegroundColor: Colors.white,
                    ),
                    segments: const [
                      ButtonSegment(value: 'O/L', label: Text('O/L')),
                      ButtonSegment(value: 'A/L', label: Text('A/L')),
                    ],
                    selected: {examLevel},
                    onSelectionChanged: (val) => setState(() => examLevel = val.first),
                  ),
                  
                  const SizedBox(height: 40),
                  
                  // Continue Button
                  SizedBox(
                    height: 55,
                    child: ElevatedButton(
                      onPressed: _handleLogin,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: navy,
                        elevation: 4,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                      ),
                      child: _isProcessing
                          ? const CircularProgressIndicator(color: Colors.white)
                          : Text(
                              selectedLang == "English" ? "CONTINUE" : "ඉදිරියට",
                              style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                            ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}