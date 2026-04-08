import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ReviewPage extends StatelessWidget {
  final List questions;
  final List<int?> userAnswers;
  final String subjectName;

  const ReviewPage({
    super.key,
    required this.questions,
    required this.userAnswers,
    required this.subjectName,
  });

  // Saves marks & progress to local storage (Offline)
  Future<void> _saveResults(int score, int total) async {
    final prefs = await SharedPreferences.getInstance();
    
    // Update Best Score
    int existingBest = prefs.getInt('${subjectName}_best_score') ?? 0;
    if (score > existingBest) {
      await prefs.setInt('${subjectName}_best_score', score);
    }

    // Update Progress Percentage (e.g. 0.8 for 80%)
    double progress = score / total;
    double existingProgress = prefs.getDouble('${subjectName}_progress') ?? 0.0;
    if (progress > existingProgress) {
      await prefs.setDouble('${subjectName}_progress', progress);
    }
    
    // Set badge if they passed (e.g., 75% or higher)
    if (progress >= 0.75) {
      await prefs.setBool('${subjectName}_badge', true);
    }
  }

  @override
  Widget build(BuildContext context) {
    int score = 0;
    for (int i = 0; i < questions.length; i++) {
      if (userAnswers[i] == questions[i]['correctIndex']) score++;
    }

    // Trigger saving logic immediately
    _saveResults(score, questions.length);

    return Scaffold(
      appBar: AppBar(
        title: const Text("Quiz Results"),
        automaticallyImplyLeading: false, // Prevents going back to quiz mid-review
      ),
      body: Column(
        children: [
          // Motivational Header
          Container(
            padding: const EdgeInsets.all(30),
            width: double.infinity,
            decoration: BoxDecoration(
              color: Colors.indigo.shade50,
              borderRadius: const BorderRadius.vertical(bottom: Radius.circular(30)),
            ),
            child: Column(
              children: [
                Icon(
                  score >= (questions.length * 0.75) ? Icons.emoji_events : Icons.auto_awesome,
                  size: 60,
                  color: Colors.amber,
                ),
                const SizedBox(height: 10),
                Text(
                  score >= (questions.length * 0.75) ? "Masterpiece! 🏆" : "Keep Growing! 🌱",
                  style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                ),
                Text("You scored $score out of ${questions.length}", 
                  style: const TextStyle(fontSize: 18, color: Colors.indigo)),
              ],
            ),
          ),
          
          const Padding(
            padding: EdgeInsets.all(16.0),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text("Answer Sheet Review", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
            ),
          ),

          // Answer Sheet List
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: questions.length,
              itemBuilder: (context, i) {
                bool isCorrect = userAnswers[i] == questions[i]['correctIndex'];
                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: ExpansionTile(
                    leading: Icon(
                      isCorrect ? Icons.check_circle : Icons.cancel,
                      color: isCorrect ? Colors.green : Colors.red,
                    ),
                    title: Text(questions[i]['question']),
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "Your Answer: ${userAnswers[i] == -1 ? 'Time Out' : questions[i]['options'][userAnswers[i] ?? 0]}",
                              style: TextStyle(color: isCorrect ? Colors.green : Colors.red, fontWeight: FontWeight.bold),
                            ),
                            Text(
                              "Correct Answer: ${questions[i]['options'][questions[i]['correctIndex']]}",
                              style: const TextStyle(color: Colors.green),
                            ),
                            const Divider(),
                            Text(
                              "💡 Explanation: ${questions[i]['explanation']}",
                              style: const TextStyle(fontStyle: FontStyle.italic, color: Colors.grey),
                            ),
                          ],
                        ),
                      )
                    ],
                  ),
                );
              },
            ),
          ),

          // Return Button
          Padding(
            padding: const EdgeInsets.all(20.0),
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(double.infinity, 55),
                backgroundColor: Colors.indigo,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
              ),
              onPressed: () => Navigator.pop(context),
              child: const Text("BACK TO SUBJECTS"),
            ),
          ),
        ],
      ),
    );
  }
}