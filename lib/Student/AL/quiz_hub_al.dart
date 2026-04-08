import 'package:flutter/material.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_application_1/Student/AL/quiz_topics_al.dart'; 
import 'package:flutter_application_1/Student/database_helper.dart';

class QuizHubALpage extends StatefulWidget {
  final int userId;
  final String lang;
  final List<String> selectedSubjects;

  const QuizHubALpage({
    super.key, 
    required this.userId, 
    required this.lang, 
    required this.selectedSubjects, required List<dynamic> subjects,
  });

  @override
  State<QuizHubALpage> createState() => _QuizHubALpageState();
}

class _QuizHubALpageState extends State<QuizHubALpage> {
  final Color navy = const Color(0xFF1A237E);
  bool _hasNewQuiz = false; 
  bool _isLoading = true;
  Map<String, double> subjectProgress = {};

final List<Map<String, dynamic>> subjectMetadataAL = [
  // --- General / Mandatory ---
  {"name": "General English", "icon": Icons.translate_rounded, "color": const Color(0xFF8B5CF6)},
  {"name": "GIT", "icon": Icons.terminal_rounded, "color": const Color(0xFF6366F1)},
  {"name": "Common General Test", "icon": Icons.quiz_rounded, "color": const Color(0xFF64748B)},

  // --- Physical Science (Maths) ---
  {"name": "Combined Mathematics", "icon": Icons.calculate_rounded, "color": const Color(0xFF3B82F6)},
  {"name": "Physics", "icon": Icons.bolt_rounded, "color": const Color(0xFFF59E0B)},
  {"name": "Chemistry", "icon": Icons.science_rounded, "color": const Color(0xFF10B981)},

  // --- Biological Science ---
  {"name": "Biology", "icon": Icons.biotech_rounded, "color": const Color(0xFF059669)},
  {"name": "Agricultural Science", "icon": Icons.eco_rounded, "color": const Color(0xFF84CC16)},

  // --- Commerce ---
  {"name": "Accounting", "icon": Icons.account_balance_wallet_rounded, "color": const Color(0xFF1E293B)},
  {"name": "Business Studies", "icon": Icons.business_center_rounded, "color": const Color(0xFF475569)},
  {"name": "Economics", "icon": Icons.trending_up_rounded, "color": const Color(0xFF0891B2)},

  // --- Technology ---
  {"name": "Engineering Technology", "icon": Icons.precision_manufacturing_rounded, "color": const Color(0xFF4338CA)},
  {"name": "Biosystems Technology", "icon": Icons.grass_rounded, "color": const Color(0xFF15803D)},
  {"name": "Science for Technology", "icon": Icons.settings_input_component_rounded, "color": const Color(0xFFB91C1C)},

  // --- Arts / Humanities ---
  {"name": "Political Science", "icon": Icons.gavel_rounded, "color": const Color(0xFFB45309)},
  {"name": "History", "icon": Icons.account_balance_rounded, "color": const Color(0xFF78350F)},
  {"name": "Geography", "icon": Icons.explore_rounded, "color": const Color(0xFF0EA5E9)},
  {"name": "Logic", "icon": Icons.psychology_rounded, "color": const Color(0xFFDB2777)},
  {"name": "Sinhala", "icon": Icons.menu_book_rounded, "color": const Color(0xFFEF4444)},
];

  @override
  void initState() {
    super.initState();
    _initData();
  }

  Future<void> _initData() async {
    await _checkConnectivity();
    await _loadOverallProgress();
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

  String _t(String eng, String sin) => widget.lang == "English" ? eng : sin;

  @override
  Widget build(BuildContext context) {
    final filteredSubjects = subjectMetadataAL
        .where((meta) => widget.selectedSubjects.contains(meta['name']))
        .toList();

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: CustomScrollView(
        slivers: [
          // 1. HCI: Bold, clear header with search-like feel
          SliverAppBar(
            expandedHeight: 100,
            floating: false,
            pinned: true,
            backgroundColor: navy,
            flexibleSpace: FlexibleSpaceBar(
              titlePadding: const EdgeInsetsDirectional.only(start: 20, bottom: 16),
              title: Text(
                _t("Quiz Hub", "ප්‍රශ්නාවලිය"),
                style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 20, color: Colors.white),
              ),
              background: Container(color: navy),
            ),
          ),

          // 2. Notification (If applicable)
          if (_hasNewQuiz)
            SliverToBoxAdapter(
              child: _buildHciNotification(),
            ),

          // 3. The Subject Grid
          SliverPadding(
            padding: const EdgeInsets.all(20),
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
              MaterialPageRoute(builder: (_) => TopicListPageAL(subject: title, lang: widget.lang, userId: widget.userId)),
            );
            if (mounted) _loadOverallProgress(); 
          },
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Icon Section
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, color: color, size: 28),
                ),
                const Spacer(),
                // Text Section
                Text(
                  displayName,
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Color(0xFF1E293B)),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 8),
                // Progress Bar (Linear is easier to compare horizontally than circular)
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
      "Combined Mathematics": "සංයුක්ත ගණිතය",
    "Physics": "භෞතික විද්‍යාව",
    "Chemistry": "රසායන විද්‍යාව",
    "Biology": "ජීව විද්‍යාව",
    "Agricultural Science": "කෘෂිකර්ම විද්‍යාව",
    "Accounting": "ගිණුම්කරණය",
    "Business Studies": "ව්‍යාපාර අධ්‍යයනය",
    "Economics": "ආර්ථික විද්‍යාව",
    "ICT": "තොරතුරු තාක්ෂණය",
    "Engineering Technology": "ඉංජිනේරු තාක්ෂණවේදය",
    "Biosystems Technology": "ජෛව පද්ධති තාක්ෂණවේදය",
    "Science for Technology": "තාක්ෂණවේදය සඳහා විද්‍යාව",
    "Political Science": "දේශපාලන විද්‍යාව",
    "History": "ඉතිහාසය",
    "Geography": "භූගෝල විද්‍යාව",
    "Logic": "තර්ක ශාස්ත්‍රය",
    "Sinhala": "සිංහල",
    };
    return m[s] ?? s;
  }
}