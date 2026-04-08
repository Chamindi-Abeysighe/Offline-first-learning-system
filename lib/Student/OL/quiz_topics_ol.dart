import 'package:flutter/material.dart';
import 'package:flutter_application_1/Student/OL/quiz_page_ol.dart';
import 'package:flutter_application_1/Student/database_helper.dart';

class TopicListPage extends StatefulWidget {
  final String subject;
  final String lang;
  final int userId;

  const TopicListPage({
    super.key, 
    required this.subject, 
    required this.lang, 
    required this.userId
  });

  @override
  State<TopicListPage> createState() => _TopicListPageState();
}

class _TopicListPageState extends State<TopicListPage> {
  List<String> topics = [];
  Map<String, int> completedCount = {}; 
  final int totalQuizzesPerTopic = 3; 
  
  final Color primaryNavy = const Color(0xFF1A237E);
  final Color accentOrange = const Color(0xFFFF9800);
  final Color successGreen = const Color(0xFF4CAF50);

  @override
  void initState() {
    super.initState();
    _loadTopics();
    _loadProgress();
  }

  void _loadTopics() {
    // Subject to Topic Mapping
    final Map<String, List<String>> subjectMap = {
      "Mathematics": ["Algebra", "Geometry", "Percentages"],
      "History": ["Ancient_History", "Modern_History"],
      "Science": ["Physics", "Chemistry", "Biology"],
    };

    setState(() {
      topics = subjectMap[widget.subject] ?? ["General"];
    });
  }

  Future<void> _loadProgress() async {
    final db = DBHelper();
    Map<String, int> counts = {};

    for (var topic in topics) {
      // Use the specific helper method from our updated DBHelper
      final results = await db.getResultsByTopic(widget.userId, widget.subject, topic);
      
      // Count unique quiz levels (quiz1, quiz2, quiz3) completed for this topic
      final uniqueQuizzes = results.map((row) => row['topic']).toSet();
      counts[topic] = uniqueQuizzes.length;
    }

    if (mounted) {
      setState(() {
        completedCount = counts;
      });
    }
  }

  void _showQuizSelection(String topic) {
    String t(String eng, String sin) => widget.lang == "English" ? eng : sin;

    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
      ),
      builder: (context) {
        return Container(
          padding: const EdgeInsets.symmetric(vertical: 30, horizontal: 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                "${t("Select Quiz for", "ප්‍රශ්න පත්‍රය තෝරන්න")} ${widget.lang == "Sinhala" ? _translateTopic(topic) : topic.replaceAll('_', ' ')}",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: primaryNavy),
              ),
              const SizedBox(height: 20),
              _buildQuizOption(topic, t("Quiz 1 - Basic", "ප්‍රශ්න පත්‍රය 1 - මූලික")),
              _buildQuizOption(topic, t("Quiz 2 - Intermediate", "ප්‍රශ්න පත්‍රය 2 - මධ්‍යම")),
              _buildQuizOption(topic, t("Quiz 3 - Advanced", "ප්‍රශ්න පත්‍රය 3 - උසස්")),
            ],
          ),
        );
      },
    );
  }

  Widget _buildQuizOption(String topic, String displayName) {
    return ListTile(
      leading: const Icon(Icons.assignment_outlined, color: Colors.orange),
      title: Text(displayName, style: const TextStyle(fontWeight: FontWeight.w600)),
      trailing: const Icon(Icons.play_arrow_rounded, color: Colors.grey),
      onTap: () {
        Navigator.pop(context);
        _startQuiz(topic);
      },
    );
  }

  void _startQuiz(String topic) async {
    // Await the return to trigger a progress refresh
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => QuizPageFromJson(
          subject: widget.subject,
          topicName: topic,
          lang: widget.lang,
          userId: widget.userId,
        ),
      ),
    );
    _loadProgress(); 
  }

  @override
  Widget build(BuildContext context) {
    String t(String eng, String sin) => widget.lang == "English" ? eng : sin;

    return Scaffold(
      backgroundColor: const Color(0xFFF1F3F6),
      appBar: AppBar(
        title: Text(widget.lang == "Sinhala" ? _translateSubject(widget.subject) : widget.subject),
        backgroundColor: primaryNavy,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: topics.length,
        itemBuilder: (context, index) {
          String topic = topics[index];
          int done = completedCount[topic] ?? 0;
          double progressValue = (done / totalQuizzesPerTopic).clamp(0.0, 1.0);
          bool isComplete = done >= totalQuizzesPerTopic;

          return Card(
            margin: const EdgeInsets.only(bottom: 12),
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: BorderSide(color: isComplete ? successGreen.withOpacity(0.5) : Colors.transparent, width: 1.5)
            ),
            child: ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              onTap: () => _showQuizSelection(topic),
              title: Row(
                children: [
                  Expanded(
                    child: Text(
                      widget.lang == "Sinhala" ? _translateTopic(topic) : topic.replaceAll('_', ' '),
                      style: TextStyle(color: primaryNavy, fontWeight: FontWeight.bold, fontSize: 17),
                    ),
                  ),
                  if (isComplete) Icon(Icons.check_circle, color: successGreen, size: 22),
                ],
              ),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 12),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: LinearProgressIndicator(
                      value: progressValue,
                      backgroundColor: Colors.grey[200],
                      color: isComplete ? successGreen : accentOrange,
                      minHeight: 10,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    "$done / $totalQuizzesPerTopic ${t("Quizzes Completed", "ප්‍රශ්න පත්‍ර අවසන්")}",
                    style: TextStyle(fontWeight: FontWeight.w600, color: Colors.blueGrey[600], fontSize: 13),
                  ),
                ],
              ),
              trailing: Icon(
                isComplete ? Icons.stars_rounded : Icons.play_circle_outline_rounded, 
                color: isComplete ? Colors.amber : primaryNavy, 
                size: 32
              ),
            ),
          );
        },
      ),
    );
  }

  // --- Translation Helpers ---
  String _translateSubject(String s) {
    if (widget.lang == "English") return s;
    Map<String, String> m = {
      "Mathematics": "ගණිතය", 
      "History": "ඉතිහාසය", 
      "Science": "විද්‍යාව"
    };
    return m[s] ?? s;
  }

  String _translateTopic(String t) {
    if (widget.lang == "English") return t.replaceAll('_', ' ');
    Map<String, String> m = {
      "Algebra": "වීජ ගණිතය", 
      "Geometry": "ජ්‍යාමිතිය", 
      "Percentages": "ප්‍රතිශත",
      "Physics": "භෞතික විද්‍යාව",
      "Chemistry": "රසායන විද්‍යාව",
      "Biology": "ජීව විද්‍යාව",
      "Ancient_History": "පුරාණ ඉතිහාසය",
      "Modern_History": "නූතන ඉතිහාසය"
    };
    return m[t] ?? t.replaceAll('_', ' ');
  }
}