import 'package:flutter/material.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_application_1/Student/OL/quiz_topics_ol.dart'; 
import 'package:flutter_application_1/Student/database_helper.dart';

class QuizHubPage extends StatefulWidget {
  final int userId;
  final String lang;
  final List<String> selectedSubjects;

  const QuizHubPage({
    super.key, 
    required this.userId, 
    required this.lang, 
    required this.selectedSubjects, 
    required List<dynamic> subjects,
  });

  @override
  State<QuizHubPage> createState() => _QuizHubPageState();
}

class _QuizHubPageState extends State<QuizHubPage> {
  final Color navy = const Color(0xFF1A237E);
  bool _hasNewQuiz = false; 
  bool _isLoading = true;
  Map<String, double> subjectProgress = {};
  
  // Badge totals
  int goldBadges = 0;
  int silverBadges = 0;
  int bronzeBadges = 0;

  final List<Map<String, dynamic>> subjectMetadata = [
    {"name": "Mathematics", "icon": Icons.calculate_rounded, "color": const Color(0xFF3B82F6)},
    {"name": "Science", "icon": Icons.science_rounded, "color": const Color(0xFF10B981)},
    {"name": "History", "icon": Icons.account_balance_rounded, "color": const Color(0xFFF59E0B)},
    {"name": "English", "icon": Icons.translate_rounded, "color": const Color(0xFF8B5CF6)},
    {"name": "Sinhala", "icon": Icons.menu_book_rounded, "color": const Color(0xFFEF4444)},
    {"name": "Religion", "icon": Icons.self_improvement_rounded, "color": const Color(0xFF06B6D4)},
    {"name": "ICT", "icon": Icons.terminal_rounded, "color": const Color(0xFF6366F1)},
    {"name": "Commerce", "icon": Icons.trending_up_rounded, "color": const Color(0xFF1E293B)},
    {"name": "Geography", "icon": Icons.explore_rounded, "color": const Color(0xFF0EA5E9)},
    {"name": "Agriculture", "icon": Icons.eco_rounded, "color": const Color(0xFF84CC16)},
    {"name": "Health", "icon": Icons.favorite_rounded, "color": const Color(0xFFEC4899)},
    {"name": "Media", "icon": Icons.podcasts_rounded, "color": const Color(0xFFF97316)},
  ];

  @override
  void initState() {
    super.initState();
    _initData();
  }

  Future<void> _initData() async {
    await _checkConnectivity();
    await _loadOverallProgress();
    await _loadBadgeData(); // Fetch badge counts
    if (mounted) setState(() => _isLoading = false);
  }

  Future<void> _checkConnectivity() async {
    final List<ConnectivityResult> results = await Connectivity().checkConnectivity();
    if (!mounted) return;
    if (results.isNotEmpty && results.first != ConnectivityResult.none) {
      setState(() => _hasNewQuiz = true); 
    }
  }

  Future<void> _loadOverallProgress() async {
    final db = DBHelper();
    Map<String, double> updatedProgress = {};
    for (String subjectName in widget.selectedSubjects) {
      double avg = await db.getSubjectAverage(widget.userId, subjectName);
      updatedProgress[subjectName] = avg;
    }
    if (!mounted) return;
    setState(() => subjectProgress = updatedProgress);
  }

  // Logic to count badges from the results table
  Future<void> _loadBadgeData() async {
    final db = DBHelper();
    final results = await db.getAllResults(widget.userId);
    int g = 0, s = 0, b = 0;

    for (var res in results) {
      String badge = res['badge']?.toString().toLowerCase() ?? "";
      if (badge.contains('gold')) g++;
      else if (badge.contains('silver')) s++;
      else if (badge.contains('bronze')) b++;
    }

    if (mounted) {
      setState(() {
        goldBadges = g;
        silverBadges = s;
        bronzeBadges = b;
      });
    }
  }

  String _t(String eng, String sin) => widget.lang == "English" ? eng : sin;

  @override
  Widget build(BuildContext context) {
    final filteredSubjects = subjectMetadata
        .where((meta) => widget.selectedSubjects.contains(meta['name']))
        .toList();

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 100,
            floating: false,
            pinned: true,
            backgroundColor: navy,
            flexibleSpace: FlexibleSpaceBar(
              titlePadding: const EdgeInsetsDirectional.only(start: 20, bottom: 16),
              title: Text(
                _t("Quiz Hub", "ප්‍රශ්න පත්‍ර"),
                style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 20, color: Colors.white),
              ),
              background: Container(color: navy),
            ),
          ),

          // 1. New: Badge Motivation Section
          SliverToBoxAdapter(
            child: _buildBadgeSection(),
          ),

          if (_hasNewQuiz)
            SliverToBoxAdapter(
              child: _buildHciNotification(),
            ),

          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 20),
            sliver: _isLoading 
              ? const SliverFillRemaining(child: Center(child: CircularProgressIndicator()))
              : filteredSubjects.isEmpty 
                  ? SliverFillRemaining(child: _buildEmptyState())
                  : SliverGrid(
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        crossAxisSpacing: 16,
                        mainAxisSpacing: 16,
                        childAspectRatio: 0.82,
                      ),
                      delegate: SliverChildBuilderDelegate(
                        (context, index) {
                          final item = filteredSubjects[index];
                          return _buildHciCard(item['name'], item['icon'], item['color']);
                        },
                        childCount: filteredSubjects.length,
                      ),
                    ),
          ),
        ],
      ),
    );
  }

  Widget _buildBadgeSection() {
    return Container(
      margin: const EdgeInsets.fromLTRB(20, 20, 20, 10),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 4)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            _t("Achievements", "ජයග්‍රහණ"),
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Color(0xFF1E293B)),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _badgeItem(Icons.workspace_premium, const Color(0xFFFFD700), goldBadges, _t("Gold", "රන්")),
              _badgeItem(Icons.stars, const Color(0xFFC0C0C0), silverBadges, _t("Silver", "රිදී")),
              _badgeItem(Icons.emoji_events, const Color(0xFFCD7F32), bronzeBadges, _t("Bronze", "ලෝකඩ")),
            ],
          ),
        ],
      ),
    );
  }

  Widget _badgeItem(IconData icon, Color color, int count, String label) {
    return Column(
      children: [
        Icon(icon, color: color, size: 36),
        const SizedBox(height: 4),
        Text(
          "$count",
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
        ),
        Text(
          label,
          style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
        ),
      ],
    );
  }

  Widget _buildHciCard(String title, IconData icon, Color color) {
    double progress = subjectProgress[title] ?? 0.0;
    String displayName = widget.lang == "English" ? title : _translateSubject(title);

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.12),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(24),
          onTap: () async {
            await Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => TopicListPage(subject: title, lang: widget.lang, userId: widget.userId)),
            );
            if (mounted) {
              _loadOverallProgress();
              _loadBadgeData(); // Refresh badges when returning
            }
          },
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, color: color, size: 28),
                ),
                const Spacer(),
                Text(
                  displayName,
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Color(0xFF1E293B)),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(
                    value: progress / 100,
                    minHeight: 6,
                    backgroundColor: Colors.grey[100],
                    color: color,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  "${progress.toInt()}% " + _t("Complete", "අවසන්"),
                  style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Colors.blueGrey.shade400),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHciNotification() {
    return Container(
      margin: const EdgeInsets.fromLTRB(20, 16, 20, 0),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFFEF3C7),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFFDE68A)),
      ),
      child: Row(
        children: [
          const Icon(Icons.tips_and_updates_rounded, color: Color(0xFFD97706)),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              _t("Check out new quizzes!", "අලුත් ප්‍රශ්න පත්‍ර පරීක්ෂා කරන්න!"),
              style: const TextStyle(color: Color(0xFF92400E), fontWeight: FontWeight.bold),
            ),
          ),
          IconButton(
            onPressed: () => setState(() => _hasNewQuiz = false),
            icon: const Icon(Icons.close, size: 18),
          )
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.subject_rounded, size: 64, color: Colors.grey[300]),
          const SizedBox(height: 16),
          Text(_t("No subjects selected", "කිසිදු විෂයයක් තෝරාගෙන නැත")),
        ],
      ),
    );
  }

  String _translateSubject(String s) {
    Map<String, String> m = {
      "Mathematics": "ගණිතය", "Science": "විද්‍යාව", "History": "ඉතිහාසය",
      "English": "ඉංග්‍රීසි", "Sinhala": "සිංහල", "Religion": "ආගම",
      "ICT": "තොරතුරු තාක්ෂණය", "Commerce": "වාණිජ", "Geography": "භූගෝල විද්‍යාව",
      "Agriculture": "කෘෂිකර්මය", "Health": "සෞඛ්‍යය", "Media": "මාධ්‍ය අධ්‍යයනය"
    };
    return m[s] ?? s;
  }
}