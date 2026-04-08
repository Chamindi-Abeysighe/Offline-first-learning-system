import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_application_1/Teacher/teacher_history.dart';


class QuizBuilderPage extends StatefulWidget {
  final String teacherId;
  final Map<String, dynamic> metadata;

  const QuizBuilderPage({super.key, required this.teacherId, required this.metadata});

  @override
  State<QuizBuilderPage> createState() => _QuizBuilderPageState();
}

class _QuizBuilderPageState extends State<QuizBuilderPage> {
  final List<Map<String, dynamic>> questions = [];

  final _questionController = TextEditingController();
  final _optionControllers = List.generate(4, (_) => TextEditingController());
  final _explanationController = TextEditingController();
  int correctIndex = 0;

  void _addQuestion() {
    if (_questionController.text.isEmpty ||
        _optionControllers.any((c) => c.text.isEmpty)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Fill all fields")),
      );
      return;
    }

    questions.add({
      "question": _questionController.text,
      "options": _optionControllers.map((c) => c.text).toList(),
      "correctIndex": correctIndex,
      "explanation": _explanationController.text,
    });

    _questionController.clear();
    for (var c in _optionControllers) c.clear();
    _explanationController.clear();
    correctIndex = 0;

    setState(() {});
  }

  Future<void> _submitQuiz() async {
    if (questions.length < 3) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Add at least 3 questions")),
      );
      return;
    }

    await FirebaseFirestore.instance
        .collection("quizzes")
        .doc(widget.teacherId)
        .collection("quizList")
        .add({
          ...widget.metadata,
          "questions": questions,
          "createdAt": Timestamp.now(),
        });

    if (mounted) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => HistoryPage(teacherId: widget.teacherId)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Build Quiz")),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextField(controller: _questionController, decoration: const InputDecoration(labelText: "Question")),
          const SizedBox(height: 10),
          for (int i = 0; i < 4; i++)
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _optionControllers[i],
                    decoration: InputDecoration(labelText: "Option ${i + 1}"),
                  ),
                ),
                Radio<int>(
                  value: i,
                  groupValue: correctIndex,
                  onChanged: (val) => setState(() => correctIndex = val!),
                ),
              ],
            ),
          TextField(controller: _explanationController, decoration: const InputDecoration(labelText: "Explanation")),
          const SizedBox(height: 10),
          ElevatedButton(onPressed: _addQuestion, child: const Text("Add Question")),
          const Divider(),
          const Text("Review Questions", style: TextStyle(fontWeight: FontWeight.bold)),
          ...questions.map((q) => Card(
                margin: const EdgeInsets.symmetric(vertical: 8),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text("Q: ${q["question"]}", style: const TextStyle(fontWeight: FontWeight.bold)),
                      const SizedBox(height: 6),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: List.generate(4, (i) {
                          final option = q["options"][i];
                          final isCorrect = i == q["correctIndex"];
                          return Text(
                            "${i + 1}. $option ${isCorrect ? "(Correct)" : ""}",
                            style: TextStyle(color: isCorrect ? Colors.green : Colors.black),
                          );
                        }),
                      ),
                      const SizedBox(height: 6),
                      Text("Explanation: ${q["explanation"]}", style: const TextStyle(color: Colors.blueGrey)),
                    ],
                  ),
                ),
              )),
          const SizedBox(height: 20),
          ElevatedButton(onPressed: _submitQuiz, child: const Text("Submit Quiz")),
        ],
      ),
    );
  }
}
