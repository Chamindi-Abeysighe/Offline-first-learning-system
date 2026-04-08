import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class QuizUploadPage extends StatefulWidget {
  final String teacherId;
  const QuizUploadPage({super.key, required this.teacherId});

  @override
  State<QuizUploadPage> createState() => _QuizUploadPageState();
}

class _QuizUploadPageState extends State<QuizUploadPage> {
  final TextEditingController quizTitleEnController = TextEditingController();
  final TextEditingController quizTitleSiController = TextEditingController();
  List<QuestionItem> questions = [];

  bool isLoading = false;

  // Professional Color Palette
  final Color primaryNavy = const Color(0xFF1A237E);
  final Color accentOrange = const Color(0xFFFF9800);
  final Color bgGray = const Color(0xFFF8FAFC);

  void addQuestion() {
    setState(() {
      questions.add(QuestionItem());
    });
  }

  void removeQuestion(int index) {
    setState(() {
      questions.removeAt(index);
    });
  }

  void previewQuiz() {
    if (quizTitleEnController.text.isEmpty || questions.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Add a title and at least one question")),
      );
      return;
    }

    Navigator.of(context).push(MaterialPageRoute(
      builder: (_) => QuizPreviewPage(
        quizTitleEn: quizTitleEnController.text,
        quizTitleSi: quizTitleSiController.text,
        questions: questions,
      ),
    ));
  }

  Future<void> submitQuiz() async {
    if (quizTitleEnController.text.isEmpty || questions.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Add a title and at least one question")),
      );
      return;
    }

    setState(() => isLoading = true);

    try {
      final quizRef = await FirebaseFirestore.instance.collection('quizzes').add({
        "title_en": quizTitleEnController.text,
        "title_si": quizTitleSiController.text,
        "uploaded_by": widget.teacherId,
        "status": "pending",
        "created_at": FieldValue.serverTimestamp(),
      });

      for (var q in questions) {
        await quizRef.collection('questions').add({
          "question_en": q.questionEnController.text,
          "question_si": q.questionSiController.text,
          "options": q.options
              .map((o) => {"en": o.en.text, "si": o.si.text})
              .toList(),
          "correct_index": q.correctOptionIndex,
        });
      }

      setState(() {
        quizTitleEnController.clear();
        quizTitleSiController.clear();
        questions.clear();
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Quiz uploaded successfully")),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: $e")),
      );
    } finally {
      setState(() => isLoading = false);
    }
  }

  // HCI Component: Styled Input Decoration
  InputDecoration _inputStyle(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon, color: primaryNavy, size: 20),
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: Colors.grey.shade200)),
      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: primaryNavy, width: 2)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgGray,
      appBar: AppBar(
        title: const Text("Create New Quiz", style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 0.5)),
        backgroundColor: primaryNavy,
        elevation: 0,
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header Section
            Text("Quiz Identity", style: TextStyle(color: primaryNavy, fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            TextField(controller: quizTitleEnController, decoration: _inputStyle("Quiz Title (English)", Icons.title)),
            const SizedBox(height: 12),
            TextField(controller: quizTitleSiController, decoration: _inputStyle("විෂය මාතෘකාව (Sinhala)", Icons.translate)),
            
            const SizedBox(height: 32),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text("Questions List", style: TextStyle(color: primaryNavy, fontSize: 18, fontWeight: FontWeight.bold)),
                Text("${questions.length} Items", style: TextStyle(color: Colors.grey.shade600, fontWeight: FontWeight.w500)),
              ],
            ),
            const Divider(height: 32),

            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: questions.length,
              itemBuilder: (_, index) {
                final q = questions[index];
                return Container(
                  margin: const EdgeInsets.only(bottom: 24),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 15, offset: const Offset(0, 5))],
                  ),
                  child: Column(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        decoration: BoxDecoration(
                          color: primaryNavy.withOpacity(0.05),
                          borderRadius: const BorderRadius.only(topLeft: Radius.circular(20), topRight: Radius.circular(20)),
                        ),
                        child: Row(
                          children: [
                            CircleAvatar(radius: 14, backgroundColor: primaryNavy, child: Text("${index + 1}", style: const TextStyle(color: Colors.white, fontSize: 12))),
                            const SizedBox(width: 12),
                            const Text("Question Content", style: TextStyle(fontWeight: FontWeight.bold)),
                            const Spacer(),
                            IconButton(icon: const Icon(Icons.delete_outline, color: Colors.redAccent), onPressed: () => removeQuestion(index)),
                          ],
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          children: [
                            TextField(controller: q.questionEnController, decoration: _inputStyle("Question English", Icons.help_outline)),
                            const SizedBox(height: 12),
                            TextField(controller: q.questionSiController, decoration: _inputStyle("ප්‍රශ්නය සිංහලෙන්", Icons.help_outline)),
                            const SizedBox(height: 20),
                            
                            // Options Section
                            Align(alignment: Alignment.centerLeft, child: Text("Options & Correct Answer", style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Colors.grey.shade700))),
                            const SizedBox(height: 8),
                            ListView.builder(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              itemCount: q.options.length,
                              itemBuilder: (_, optIndex) {
                                return Container(
                                  margin: const EdgeInsets.only(bottom: 12),
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    color: bgGray,
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(color: q.correctOptionIndex == optIndex ? primaryNavy : Colors.transparent),
                                  ),
                                  child: Row(
                                    children: [
                                      Radio<int>(
                                        activeColor: primaryNavy,
                                        value: optIndex,
                                        groupValue: q.correctOptionIndex,
                                        onChanged: (val) => setState(() => q.correctOptionIndex = val ?? 0),
                                      ),
                                      Expanded(
                                        child: Column(
                                          children: [
                                            TextField(
                                              controller: q.options[optIndex].en,
                                              decoration: const InputDecoration(hintText: "Option English", isDense: true, border: InputBorder.none),
                                            ),
                                            const Divider(height: 8),
                                            TextField(
                                              controller: q.options[optIndex].si,
                                              decoration: const InputDecoration(hintText: "පිළිතුර සිංහලෙන්", isDense: true, border: InputBorder.none),
                                            ),
                                          ],
                                        ),
                                      ),
                                      IconButton(icon: const Icon(Icons.close, size: 20, color: Colors.grey), onPressed: () {
                                        setState(() {
                                          q.options.removeAt(optIndex);
                                          if (q.correctOptionIndex >= q.options.length) q.correctOptionIndex = 0;
                                        });
                                      }),
                                    ],
                                  ),
                                );
                              },
                            ),
                            OutlinedButton.icon(
                              style: OutlinedButton.styleFrom(shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)), foregroundColor: primaryNavy),
                              onPressed: () => setState(() => q.options.add(QuizOptionItem())),
                              icon: const Icon(Icons.add, size: 18),
                              label: const Text("Add Option"),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
            
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.white, foregroundColor: primaryNavy, padding: const EdgeInsets.symmetric(vertical: 15), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: BorderSide(color: primaryNavy))),
                    onPressed: addQuestion,
                    icon: const Icon(Icons.add_circle_outline),
                    label: const Text("NEW QUESTION"),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(backgroundColor: accentOrange, foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(vertical: 15), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                    onPressed: previewQuiz,
                    icon: const Icon(Icons.visibility_outlined),
                    label: const Text("PREVIEW"),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            isLoading
                ? const Center(child: CircularProgressIndicator())
                : SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(backgroundColor: primaryNavy, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)), elevation: 4),
                      onPressed: submitQuiz,
                      child: const Text("PUBLISH QUIZ", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, letterSpacing: 1)),
                    ),
                  ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }
}

class QuestionItem {
  TextEditingController questionEnController = TextEditingController();
  TextEditingController questionSiController = TextEditingController();
  List<QuizOptionItem> options = [QuizOptionItem(), QuizOptionItem()];
  int correctOptionIndex = 0;
}

class QuizOptionItem {
  TextEditingController en = TextEditingController();
  TextEditingController si = TextEditingController();
}

class QuizPreviewPage extends StatelessWidget {
  final String quizTitleEn;
  final String quizTitleSi;
  final List<QuestionItem> questions;

  const QuizPreviewPage({super.key, required this.quizTitleEn, required this.quizTitleSi, required this.questions});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(title: const Text("Quiz Preview"), backgroundColor: const Color(0xFF1A237E), elevation: 0),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(color: const Color(0xFF1A237E), borderRadius: BorderRadius.circular(15)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text("Title (EN)", style: TextStyle(color: Colors.white70, fontSize: 12)),
                Text(quizTitleEn, style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
                const SizedBox(height: 12),
                const Text("මාතෘකාව (SI)", style: TextStyle(color: Colors.white70, fontSize: 12)),
                Text(quizTitleSi, style: const TextStyle(color: Colors.white, fontSize: 18)),
              ],
            ),
          ),
          const SizedBox(height: 20),
          ...questions.asMap().entries.map((entry) {
            int idx = entry.key;
            var q = entry.value;
            return Card(
              margin: const EdgeInsets.only(bottom: 16),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text("Question ${idx + 1}", style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF1A237E))),
                    const Divider(),
                    Text("EN: ${q.questionEnController.text}"),
                    const SizedBox(height: 4),
                    Text("SI: ${q.questionSiController.text}"),
                    const SizedBox(height: 12),
                    ...q.options.asMap().entries.map((optEntry) {
                      bool isCorrect = q.correctOptionIndex == optEntry.key;
                      return Container(
                        margin: const EdgeInsets.only(bottom: 6),
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: isCorrect ? Colors.green.withOpacity(0.1) : Colors.grey.shade50,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: isCorrect ? Colors.green : Colors.grey.shade200),
                        ),
                        child: Row(
                          children: [
                            Icon(isCorrect ? Icons.check_circle : Icons.radio_button_off, size: 18, color: isCorrect ? Colors.green : Colors.grey),
                            const SizedBox(width: 10),
                            Expanded(child: Text("${optEntry.value.en.text} / ${optEntry.value.si.text}", style: TextStyle(color: isCorrect ? Colors.green.shade900 : Colors.black87))),
                          ],
                        ),
                      );
                    }).toList(),
                  ],
                ),
              ),
            );
          }).toList(),
        ],
      ),
    );
  }
}