import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ProgressPage extends StatefulWidget {
  const ProgressPage({super.key, required String lang});

  @override
  State<ProgressPage> createState() => _ProgressPageState();
}

class _ProgressPageState extends State<ProgressPage> {
  // Local state to hold data fetched from phone memory
  Map<String, double> _subjectData = {};
  double _overallProgress = 0.0;
  bool _isLoading = true;

  final List<String> _subjects = [
    "Mathematics", "Science", "History", "English", "Geography", "ICT"
  ];

  @override
  void initState() {
    super.initState();
    _loadProgressData();
  }

  // HCI Principle: Feedback Loop - Fetching the latest data to show growth
  Future<void> _loadProgressData() async {
    final prefs = await SharedPreferences.getInstance();
    double totalProgressSum = 0;
    Map<String, double> tempStats = {};

    for (String subject in _subjects) {
      // Fetch progress (0.0 to 1.0) saved by the ReviewPage
      double progress = prefs.getDouble('${subject}_progress') ?? 0.0;
      tempStats[subject] = progress;
      totalProgressSum += progress;
    }

    setState(() {
      _subjectData = tempStats;
      // Calculate overall average progress across all 6 subjects
      _overallProgress = totalProgressSum / _subjects.length;
      _isLoading = false;
    });
  }

  // Determine motivational remark based on progress
  String _getRemark(double progress) {
    if (progress >= 0.8) return "Excellent!";
    if (progress >= 0.5) return "Almost there!";
    if (progress > 0) return "Keep trying!";
    return "Not started yet";
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) return const Scaffold(body: Center(child: CircularProgressIndicator()));

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text("Keep it up, Champ! 🏆", 
            style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold)),
          Text("You've completed ${(_overallProgress * 100).toInt()}% of your syllabus.", 
            style: const TextStyle(color: Colors.grey, fontSize: 16)),
          const SizedBox(height: 30),

          // Main Progress Ring - Now Dynamic!
          Center(
            child: Stack(
              alignment: Alignment.center,
              children: [
                SizedBox(
                  width: 180,
                  height: 180,
                  child: CircularProgressIndicator(
                    value: _overallProgress,
                    strokeWidth: 15,
                    backgroundColor: Colors.blue.shade50,
                    strokeCap: StrokeCap.round,
                    valueColor: const AlwaysStoppedAnimation<Color>(Colors.blueAccent),
                  ),
                ),
                Column(
                  children: [
                    const Text("Overall", style: TextStyle(fontSize: 18, color: Colors.grey)),
                    Text("${(_overallProgress * 100).toInt()}%", 
                      style: const TextStyle(fontSize: 40, fontWeight: FontWeight.bold)),
                  ],
                )
              ],
            ),
          ),
          const SizedBox(height: 40),

          const Text("Your Achievements", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildBadge(Icons.bolt, "Fast Learner", Colors.orange, _overallProgress > 0.3),
              _buildBadge(Icons.auto_awesome, "Quiz Wiz", Colors.purple, _overallProgress > 0.6),
              _buildBadge(Icons.history_edu, "Paper King", Colors.green, _overallProgress > 0.9),
            ],
          ),
          const SizedBox(height: 40),

          const Text("Subject Breakdown", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          
          // Generate subject cards dynamically from the list
          ..._subjects.map((name) {
            double progress = _subjectData[name] ?? 0.0;
            return _buildSubjectCard(
              name, 
              progress, 
              _getRemark(progress), 
              _getSubjectColor(name)
            );
          }),
        ],
      ),
    );
  }

  Color _getSubjectColor(String name) {
    switch (name) {
      case "Mathematics": return Colors.blue;
      case "Science": return Colors.orange;
      case "English": return Colors.green;
      case "History": return Colors.brown;
      case "Geography": return Colors.teal;
      default: return Colors.indigo;
    }
  }

  Widget _buildBadge(IconData icon, String label, Color color, bool isUnlocked) {
    return Opacity(
      opacity: isUnlocked ? 1.0 : 0.3, // HCI: Visual cue for locked achievements
      child: Column(
        children: [
          CircleAvatar(
            radius: 25,
            backgroundColor: color.withOpacity(0.1),
            child: Icon(icon, color: color, size: 30),
          ),
          const SizedBox(height: 8),
          Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }

  Widget _buildSubjectCard(String title, double progress, String remark, Color color) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: Colors.grey.withOpacity(0.08), blurRadius: 10, offset: const Offset(0, 4))],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                const SizedBox(height: 4),
                Text(remark, style: TextStyle(color: color, fontWeight: FontWeight.w600, fontSize: 12)),
              ],
            ),
          ),
          SizedBox(
            width: 50,
            height: 50,
            child: Stack(
              alignment: Alignment.center,
              children: [
                CircularProgressIndicator(
                  value: progress,
                  strokeWidth: 6,
                  backgroundColor: color.withOpacity(0.1),
                  valueColor: AlwaysStoppedAnimation<Color>(color),
                ),
                Text("${(progress * 100).toInt()}%", 
                  style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold)),
              ],
            ),
          )
        ],
      ),
    );
  }
}