import 'package:flutter/material.dart';
import 'package:flutter_application_1/Student/AL/quiz_page_al.dart';
import 'package:flutter_application_1/Student/database_helper.dart';

class QuizResultPageAL extends StatefulWidget {
  final String subject;
  final String topicName;
  final String quizLevel;
  final String lang;
  final List<dynamic> questions;
  final int score;
  final int total;
  final int userId;
  final Map<int, String> studentExplanations;
  final Map<int, String> selectedAnswers; // Added to the constructor fields

  const QuizResultPageAL({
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
    required this.selectedAnswers, // Now utilized
  });

  @override
  State<QuizResultPageAL> createState() => _QuizResultPageALState();
}

class _QuizResultPageALState extends State<QuizResultPageAL> {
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
        title: Text(t("Result Review", "ප්‍රතිඵල විමර්ශනය")),
        backgroundColor: const Color(0xFF1A237E),
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(25.0),
        child: Column(
          children: [
            // --- REWARD & SCORE SUMMARY ---
            Icon(rewardIcon, size: 100, color: rewardColor),
            Text(badgeName, style: TextStyle(fontSize: 26, color: rewardColor, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)],
              ),
              child: Column(
                children: [
                  Text(t("Your Score", "ඔබේ ලකුණු ප්‍රමාණය"), style: const TextStyle(color: Colors.grey)),
                  Text("${widget.score} / ${widget.total}", 
                    style: const TextStyle(fontSize: 38, fontWeight: FontWeight.bold, color: Color(0xFF1A237E))),
                ],
              ),
            ),
            
            const SizedBox(height: 40),
            
            // --- DETAILED ANSWERS REVIEW ---
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                t("Detailed Answer Sheet", "සවිස්තරාත්මක පිළිතුරු පත්‍රය"),
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF1A237E)),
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
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(15),
                    border: Border.all(
                      color: isCorrect ? Colors.green.shade300 : Colors.red.shade300,
                      width: 1.5,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "${index + 1}. ${q['question']}",
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                      ),
                      const SizedBox(height: 15),
                      
                      // Student Answer Row
                      _reviewRow(
                        label: t("Your Choice: ", "ඔබේ තේරීම: "),
                        value: userAnswer ?? t("Skipped", "මඟ හැර ඇත"),
                        color: isCorrect ? Colors.green : Colors.red,
                        icon: isCorrect ? Icons.check_circle : Icons.cancel,
                      ),
                      
                      // Correct Answer Row (only show if student was wrong)
                      if (!isCorrect)
                        _reviewRow(
                          label: t("Correct Answer: ", "නිවැරදි පිළිතුර: "),
                          value: correctAnswer,
                          color: Colors.green,
                          icon: Icons.check_circle_outline,
                        ),

                      const Divider(height: 30),

                      // Explanation Section
                      Row(
                        children: [
                          const Icon(Icons.info_outline, size: 18, color: Color(0xFF1A237E)),
                          const SizedBox(width: 8),
                          Text(t("Explanation", "පැහැදිලි කිරීම"), 
                            style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF1A237E))),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        q['explanation'] ?? t("Review the core concepts for this topic.", "මෙම පාඩමට අදාළ මූලධර්ම නැවත අධ්‍යයනය කරන්න."),
                        style: const TextStyle(fontSize: 14, color: Colors.black54, height: 1.4),
                      ),
                    ],
                  ),
                );
              },
            ),

            const SizedBox(height: 30),

            // --- BOTTOM NAVIGATION ---
            ElevatedButton(
              onPressed: () {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(
                    builder: (_) => QuizPageFromJsonAL(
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
                foregroundColor: Colors.white,
                minimumSize: const Size(double.infinity, 60),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
              ),
              child: Text(t("RETRY QUIZ", "නැවත උත්සාහ කරන්න"), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            ),
            const SizedBox(height: 15),
            OutlinedButton(
              onPressed: () => Navigator.pop(context),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size(double.infinity, 60),
                side: const BorderSide(color: Color(0xFF1A237E), width: 2),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
              ),
              child: Text(t("EXIT TO DASHBOARD", "ප්‍රධාන මෙනුවට"), style: const TextStyle(fontSize: 17, color: Color(0xFF1A237E))),
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _reviewRow({required String label, required String value, required Color color, required IconData icon}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(icon, size: 20, color: color),
          const SizedBox(width: 10),
          Expanded(
            child: RichText(
              text: TextSpan(
                style: const TextStyle(fontSize: 15, color: Colors.black87),
                children: [
                  TextSpan(text: label),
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