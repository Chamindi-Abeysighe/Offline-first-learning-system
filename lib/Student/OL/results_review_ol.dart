import 'package:flutter/material.dart';
import 'package:flutter_application_1/Student/OL/quiz_page_ol.dart';
import 'package:flutter_application_1/Student/database_helper.dart';

class QuizResultPage extends StatefulWidget {
  final String subject;
  final String topicName;
  final String quizLevel;
  final String lang;
  final List<dynamic> questions;
  final int score;
  final int total;
  final int userId;
  final Map<int, String> studentExplanations;
  final Map<int, String> selectedAnswers; // Ensure this is stored and used

  const QuizResultPage({
    super.key,
    required this.subject,
    required this.topicName,
    required this.quizLevel,
    required this.lang,
    required this.questions,
    required this.score,
    required this.total,
    required this.userId,
    required this.studentExplanations,
    required this.selectedAnswers,
  });

  @override
  State<QuizResultPage> createState() => _QuizResultPageState();
}

class _QuizResultPageState extends State<QuizResultPage> {
  late Color rewardColor;
  late IconData rewardIcon;
  late String badgeName;

  @override
  void initState() {
    super.initState();
    _calculateRewards();
    _saveFinalProgress();
  }

  String t(String eng, String sin) => widget.lang == "English" ? eng : sin;

  void _calculateRewards() {
    double pct = widget.score / widget.total;
    if (pct >= 0.75) {
      badgeName = t("GOLD BADGE", "රන් පදක්කම");
      rewardColor = const Color(0xFFFFD700);
      rewardIcon = Icons.workspace_premium;
    } else if (pct >= 0.45) {
      badgeName = t("SILVER BADGE", "රිදී පදක්කම");
      rewardColor = const Color(0xFFC0C0C0);
      rewardIcon = Icons.stars;
    } else {
      badgeName = t("BRONZE BADGE", "ලෝකඩ පදක්කම");
      rewardColor = const Color(0xFFCD7F32);
      rewardIcon = Icons.emoji_events;
    }
  }

  Future<void> _saveFinalProgress() async {
    final db = DBHelper();
    final studentData = await db.getStudent();
    String studentName = studentData?['name'] ?? "Unknown Student";

    await db.saveQuizResult(
      userId: widget.userId,
      studentName: studentName,
      subject: widget.subject,
      topic: "${widget.topicName}_${widget.quizLevel}",
      score: widget.score.toDouble(),
      badge: badgeName,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        title: Text(t("Quiz Review", "ප්‍රතිඵල විමර්ශනය")),
        backgroundColor: const Color(0xFF1A237E),
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            // --- TOP SCORE SECTION ---
            Center(
              child: Column(
                children: [
                  Icon(rewardIcon, size: 80, color: rewardColor),
                  Text(badgeName, style: TextStyle(fontSize: 24, color: rewardColor, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 10),
                  Text(
                    "${widget.score} / ${widget.total}",
                    style: const TextStyle(fontSize: 36, fontWeight: FontWeight.bold, color: Color(0xFF1A237E)),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 30),

            // --- ANSWERS REVIEW LIST ---
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                t("Answer Review", "පිළිතුරු පරීක්ෂා කිරීම"),
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.black87),
              ),
            ),
            const SizedBox(height: 15),

            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: widget.questions.length,
              itemBuilder: (context, index) {
                final q = widget.questions[index];
                final String? userAnswer = widget.selectedAnswers[index];
                final String correctAnswer = q['answer'];
                final bool isCorrect = userAnswer == correctAnswer;

                return Container(
                  margin: const EdgeInsets.only(bottom: 20),
                  padding: const EdgeInsets.all(15),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(15),
                    border: Border.all(color: isCorrect ? Colors.green.shade200 : Colors.red.shade200),
                    boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 5)],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Q${index + 1}: ${q['question']}",
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                      ),
                      const SizedBox(height: 12),
                      
                      // User Answer
                      _buildAnswerRow(
                        label: t("Your Answer: ", "ඔබේ පිළිතුර: "),
                        value: userAnswer ?? t("Not Answered", "පිළිතුරක් ලබා දී නැත"),
                        color: isCorrect ? Colors.green : Colors.red,
                        icon: isCorrect ? Icons.check_circle : Icons.cancel,
                      ),
                      
                      // Correct Answer
                      if (!isCorrect)
                        _buildAnswerRow(
                          label: t("Correct Answer: ", "නිවැරදි පිළිතුර: "),
                          value: correctAnswer,
                          color: Colors.green,
                          icon: Icons.check_circle_outline,
                        ),

                      const Divider(height: 25),

                      // Explanation Section
                      Text(
                        t("Explanation:", "පැහැදිලි කිරීම:"),
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Color(0xFF1A237E)),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        q['explanation'] ?? t("No explanation available.", "පැහැදිලි කිරීමක් ලබා දී නැත."),
                        style: const TextStyle(fontSize: 14, fontStyle: FontStyle.italic, color: Colors.black54),
                      ),
                    ],
                  ),
                );
              },
            ),

            const SizedBox(height: 20),

            // --- BOTTOM BUTTONS ---
            ElevatedButton(
              onPressed: () {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(
                    builder: (_) => QuizPageFromJson(
                      subject: widget.subject,
                      topicName: widget.topicName,
                      lang: widget.lang,
                      userId: widget.userId,
                    ),
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFFF9800),
                minimumSize: const Size(double.infinity, 55),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
              ),
              child: Text(t("RETRY QUIZ", "නැවත උත්සාහ කරන්න"), style: const TextStyle(fontSize: 18, color: Colors.white)),
            ),
            const SizedBox(height: 10),
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(t("BACK TO TOPICS", "ආපසු යන්න"), style: const TextStyle(color: Color(0xFF1A237E))),
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildAnswerRow({required String label, required String value, required Color color, required IconData icon}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(icon, size: 18, color: color),
          const SizedBox(width: 8),
          Expanded(
            child: RichText(
              text: TextSpan(
                style: const TextStyle(fontSize: 15, color: Colors.black87),
                children: [
                  TextSpan(text: label, style: const TextStyle(fontWeight: FontWeight.w600)),
                  TextSpan(text: value, style: TextStyle(color: color, fontWeight: FontWeight.bold)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}