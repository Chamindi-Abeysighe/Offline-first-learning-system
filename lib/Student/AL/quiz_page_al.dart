import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_application_1/Student/AL/results_review_al.dart';
import 'package:flutter_application_1/Student/database_helper.dart'; 
import 'package:shared_preferences/shared_preferences.dart';

class QuizPageFromJsonAL extends StatefulWidget {
  final String subject;
  final String topicName;
  final String lang;
  final int userId;

  const QuizPageFromJsonAL({
    super.key,
    required this.subject,
    required this.topicName,
    required this.lang,
    required this.userId,
  });

  @override
  State<QuizPageFromJsonAL> createState() => _QuizPageFromJsonALState();
}

class _QuizPageFromJsonALState extends State<QuizPageFromJsonAL> {
  List<Map<String, dynamic>> questions = [];
  Map<int, String> selectedAnswers = {};
  Map<int, String> studentExplanations = {};
  TextEditingController explanationController = TextEditingController();
  int currentIndex = 0;
  bool showHint = false; 

  final Color primaryNavy = const Color(0xFF1A237E);
  final Color accentOrange = const Color(0xFFFF9800);

  @override
  void initState() {
    super.initState();
    _loadQuestions();
  }

  Future<void> _loadQuestions() async {
    final db = DBHelper();
    String fileSuffix = (widget.lang == "Sinhala") ? "si" : "en";

    // FETCH PERSONALIZATION DATA
    double avg = await db.getSubjectAverage(widget.userId, widget.subject);

    String quizLevel;
    if (avg > 7) {
      quizLevel = "quiz3"; 
    } else if (avg > 4) {
      quizLevel = "quiz2"; 
    } else {
      quizLevel = "quiz1"; 
    }

    String fileName = "assets/data/OL/Quizzes/${widget.topicName}_${quizLevel}_$fileSuffix.json";

    try {
      final data = await rootBundle.loadString(fileName);
      final jsonResult = json.decode(data);

      setState(() {
        questions = List<Map<String, dynamic>>.from(jsonResult['questions']);
        questions.shuffle(); 
      });
    } catch (e) {
      debugPrint("Target file not found: $fileName. Trying fallback...");
      _loadFallback(fileSuffix);
    }
  }

  Future<void> _loadFallback(String suffix) async {
    // FIXED: Use widget properties here to avoid undefined variables
    String fallback = "assets/data/OL/Quizzes/${widget.topicName}_quiz1_$suffix.json";
    try {
      final data = await rootBundle.loadString(fallback);
      setState(() {
        questions = List<Map<String, dynamic>>.from(json.decode(data)['questions']);
      });
    } catch (e) {
      debugPrint("Critical Error: Fallback file also missing: $fallback");
      // UI Feedback to break the loading loop
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Quiz content not found. Check asset names."))
        );
      }
    }
  }

  void _nextQuestion() async {
    studentExplanations[currentIndex] = explanationController.text;

    if (currentIndex < questions.length - 1) {
      setState(() {
        currentIndex++;
        showHint = false; 
        explanationController.text = studentExplanations[currentIndex] ?? "";
      });
    } else {
      int finalScore = 0;
      selectedAnswers.forEach((index, answer) {
        if (answer == questions[index]['answer']) {
          finalScore++;
        }
      });

      await _saveProgress();
      if (!mounted) return;

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => QuizResultPageAL(
            subject: widget.subject,
            topicName: widget.topicName,
            lang: widget.lang,
            questions: questions,
            selectedAnswers: selectedAnswers,
            score: finalScore,
            total: questions.length,
            userId: widget.userId,
            studentExplanations: studentExplanations, quizLevel: '', // FIXED: Pass the actual map
          ),
        ),
      );
    }
  }

  void _selectAnswer(String answer) {
    setState(() {
      selectedAnswers[currentIndex] = answer;
    });
  }

  Future<void> _saveProgress() async {
    final prefs = await SharedPreferences.getInstance();
    String keyPrefix = "${widget.userId}_${widget.subject}_${widget.topicName}";

    for (int i = 0; i < questions.length; i++) {
      prefs.setString("${keyPrefix}_answer_$i", selectedAnswers[i] ?? "");
      prefs.setString("${keyPrefix}_explanation_$i", studentExplanations[i] ?? "");
    }
  }

  @override
  Widget build(BuildContext context) {
    if (questions.isEmpty) {
      return Scaffold(
        body: Center(child: CircularProgressIndicator(color: primaryNavy)),
      );
    }

    final question = questions[currentIndex];
    String? selected = selectedAnswers[currentIndex];
    double progressPercent = (currentIndex + 1) / questions.length;

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        title: Text(widget.topicName, style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
        backgroundColor: primaryNavy,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Column(
        children: [
          LinearProgressIndicator(
            value: progressPercent,
            backgroundColor: Colors.grey.shade300,
            color: accentOrange,
            minHeight: 6,
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          question['question'],
                          style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w700, height: 1.4),
                        ),
                        if (question['hint'] != null) ...[
                          const Divider(height: 30),
                          if (!showHint)
                            TextButton.icon(
                              onPressed: () => setState(() => showHint = true),
                              icon: const Icon(Icons.lightbulb_outline, color: Colors.orange),
                              label: Text(widget.lang == "English" ? "View Hint" : "ඉඟිය බලන්න"),
                            )
                          else
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: Colors.orange.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text("💡 ${question['hint']}", 
                                style: const TextStyle(fontStyle: FontStyle.italic, color: Colors.brown)),
                            ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  ...List<String>.from(question['options']).map((opt) {
                    bool isSelected = selected == opt;
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(15),
                        onTap: () => _selectAnswer(opt),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: isSelected ? primaryNavy : Colors.white,
                            borderRadius: BorderRadius.circular(15),
                            border: Border.all(color: isSelected ? primaryNavy : Colors.grey.shade300, width: 2),
                          ),
                          child: Row(
                            children: [
                              CircleAvatar(
                                radius: 12,
                                backgroundColor: isSelected ? Colors.white : Colors.grey.shade200,
                                child: Text(
                                  String.fromCharCode(65 + List<String>.from(question['options']).indexOf(opt)),
                                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: isSelected ? primaryNavy : Colors.grey),
                                ),
                              ),
                              const SizedBox(width: 15),
                              Expanded(
                                child: Text(opt, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: isSelected ? Colors.white : Colors.black87)),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  }),
                  const SizedBox(height: 25),
                  Text(widget.lang == "English" ? "My Reasoning (Optional)" : "මගේ පැහැදිලි කිරීම",
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: primaryNavy)),
                  const SizedBox(height: 10),
                  TextField(
                    controller: explanationController,
                    maxLines: 3,
                    decoration: InputDecoration(
                      filled: true, fillColor: Colors.white,
                      hintText: widget.lang == "English" ? "Why did you choose this?" : "මෙම පිළිතුර තෝරාගත්තේ ඇයි?",
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide(color: Colors.grey.shade300)),
                    ),
                  ),
                  const SizedBox(height: 100),
                ],
              ),
            ),
          ),
        ],
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      floatingActionButton: Container(
        width: double.infinity,
        height: 60,
        margin: const EdgeInsets.symmetric(horizontal: 20),
        child: ElevatedButton(
          onPressed: selectedAnswers[currentIndex] != null ? _nextQuestion : null,
          style: ElevatedButton.styleFrom(
            backgroundColor: primaryNavy,
            foregroundColor: Colors.white,
            disabledBackgroundColor: Colors.grey.shade300,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
          ),
          child: Text(
            currentIndex < questions.length - 1
                ? (widget.lang == "English" ? "NEXT QUESTION" : "මීළඟ ප්‍රශ්නය")
                : (widget.lang == "English" ? "FINISH QUIZ" : "අවසන් කරන්න"),
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
        ),
      ),
    );
  }
}