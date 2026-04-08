import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter_application_1/Student/database_helper.dart';
import 'package:syncfusion_flutter_pdfviewer/pdfviewer.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';

class LessonHubOL extends StatefulWidget {
  final String lang;
  final List<String> selectedSubjects;
  final int userId;

  const LessonHubOL({
    super.key,
    required this.lang,
    required this.selectedSubjects,
    required this.userId,
  });

  @override
  State<LessonHubOL> createState() => _LessonHubOLState();
}

class _LessonHubOLState extends State<LessonHubOL> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  AudioPlayer? _audioPlayer;
  String? _currentlyPlaying;
  String _searchQuery = "";
  List<String> _bookmarkedSubjects = [];
  
  // Refined HCI Palette
  final Color navyPrimary = const Color(0xFF1A237E);
  final Color accentGold = const Color(0xFFFFC107); // Using Gold for high-priority actions
  final Color surfaceLight = const Color(0xFFF1F5F9); 

  final Map<String, List<String>> olSubjectTopics = {
    "Mathematics": ["Algebra", "Geometry", "Arithmetic", "Statistics"],
    "Science": ["Biology", "Chemistry", "Physics"],
    "History": ["Ancient Era", "Polonnaruwa Era", "Modern Era"],
    "English": ["Grammar", "Vocabulary", "Writing"],
    "ICT": ["Hardware", "Programming", "Internet"],
    "Agriculture": ["Crop Management", "Animal Husbandry"],
  };

  final Map<String, String> subjectMap = {
    "Mathematics": "ගණිතය", "Science": "විද්‍යාව", "History": "ඉතිහාසය",
    "English": "ඉංග්‍රීසි", "Sinhala": "සිංහල", "Religion": "ධර්මය",
    "ICT": "තොරතුරු තාක්ෂණය", "Geography": "භූගෝලය", "Agriculture": "කෘෂිකර්මය",
    "Algebra": "වීජ ගණිතය", "Geometry": "ජ්‍යාමිතිය", "Arithmetic": "අංක ගණිතය",
    "Biology": "ජීව විද්‍යාව", "Chemistry": "රසායන විද්‍යාව", "Physics": "භෞතික විද්‍යාව",
  };

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _audioPlayer = AudioPlayer();
    _loadBookmarks();
    _audioPlayer!.onPlayerComplete.listen((event) => setState(() => _currentlyPlaying = null));
  }

  String _t(String text) => widget.lang == "Sinhala" ? (subjectMap[text] ?? text) : text;
  String _trans(String en, String si) => widget.lang == "English" ? en : si;

  Future<void> _loadBookmarks() async {
    final bookmarkData = await DBHelper().getBookmarks(widget.userId);
    setState(() => _bookmarkedSubjects = bookmarkData.map((e) => e['subject'] as String).toList());
  }

  Future<void> _toggleBookmark(String subject, String topic) async {
    final db = DBHelper();
    if (_bookmarkedSubjects.contains(subject)) {
      await db.removeBookmark(userId: widget.userId, subject: subject, topic: topic, question: "Lesson");
    } else {
      await db.addBookmark(widget.userId, subject, topic, "Lesson", "");
    }
    await _loadBookmarks();
  }

  String _getAssetPath(String sub, String topic, String ext) {
    String subName = sub.trim().toLowerCase().replaceAll(' ', '_');
    String topicName = topic.trim().toLowerCase().replaceAll(' ', '_');
    if (ext == "pdf") {
      String langSuffix = widget.lang == "English" ? "en" : "si";
      return "assets/data/OL/Lessons/${subName}_${topicName}_$langSuffix.pdf";
    }
    return "assets/audio/${subName}_$topicName.mp3";
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: surfaceLight,
      body: Column(
        children: [
          _buildHeader(),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildMainContent(widget.selectedSubjects),
                _buildMainContent(_bookmarkedSubjects),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 50, 20, 5),
      decoration: BoxDecoration(
        color: navyPrimary,
        borderRadius: const BorderRadius.vertical(bottom: Radius.circular(30)),
        boxShadow: [BoxShadow(color: navyPrimary.withOpacity(0.3), blurRadius: 12, offset: const Offset(0, 5))],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(_trans("Lessons Hub", "පාඩම් මධ්‍යස්ථානය"),
                  style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 26, color: Colors.white)),
              const Icon(Icons.cloud_off_rounded, color: Colors.white70),
            ],
          ),
          const SizedBox(height: 20),
          TextField(
            onChanged: (v) => setState(() => _searchQuery = v),
            style: const TextStyle(color: Colors.white),
            decoration: InputDecoration(
              hintText: _trans("Search O/L lessons...", "පාඩම් සොයන්න..."),
              prefixIcon: const Icon(Icons.search_rounded, color: Colors.white70),
              filled: true,
              fillColor: Colors.white.withOpacity(0.12),
              contentPadding: EdgeInsets.zero,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide.none),
              hintStyle: const TextStyle(color: Colors.white54),
            ),
          ),
          const SizedBox(height: 10),
          TabBar(
            controller: _tabController,
            indicatorColor: accentGold,
            indicatorWeight: 4,
            labelStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            unselectedLabelColor: Colors.white54,
            tabs: [
              Tab(text: _trans("All", "සියල්ල")),
              Tab(text: _trans("Bookmarks", "ප්‍රියතම"))
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMainContent(List<String> list) {
    final filtered = list.where((s) => s.toLowerCase().contains(_searchQuery.toLowerCase())).toList();

    if (filtered.isEmpty) {
      return Center(child: Text(_t("No lessons found"), style: TextStyle(color: navyPrimary.withOpacity(0.5))));
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: filtered.length,
      itemBuilder: (context, index) {
        String sub = filtered[index];
        List<String> topics = olSubjectTopics[sub] ?? ["General Introduction"];

        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 10, offset: const Offset(0, 4))],
          ),
          child: Theme(
            data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
            child: ExpansionTile(
              leading: CircleAvatar(
                backgroundColor: navyPrimary.withOpacity(0.1),
                child: Icon(Icons.school_rounded, color: navyPrimary, size: 20),
              ),
              title: Text(_t(sub), style: TextStyle(fontWeight: FontWeight.w800, color: navyPrimary)),
              children: topics.map((topic) => _buildTopicTile(sub, topic)).toList(),
            ),
          ),
        );
      },
    );
  }

  Widget _buildTopicTile(String sub, String topic) {
    String audioPath = _getAssetPath(sub, topic, "mp3");
    bool isPlaying = _currentlyPlaying == audioPath;

    return Container(
      decoration: BoxDecoration(border: Border(top: BorderSide(color: surfaceLight))),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
        title: Text(_t(topic), style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500)),
        leading: InkWell(
          onTap: () async {
            if (isPlaying) {
              await _audioPlayer!.pause();
              setState(() => _currentlyPlaying = null);
            } else {
              try {
                await _audioPlayer!.play(AssetSource(audioPath.replaceFirst("assets/", "")));
                setState(() => _currentlyPlaying = audioPath);
              } catch (e) {
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(_trans("Audio file not available", "ශ්‍රව්‍ය ගොනුව නැත"))));
              }
            }
          },
          child: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: isPlaying ? accentGold : Colors.transparent,
              shape: BoxShape.circle,
              border: Border.all(color: accentGold, width: 1.5),
            ),
            child: Icon(
              isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded, 
              color: isPlaying ? Colors.black : accentGold,
              size: 20
            ),
          ),
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: Icon(
                _bookmarkedSubjects.contains(sub) ? Icons.bookmark_rounded : Icons.bookmark_border_rounded, 
                color: _bookmarkedSubjects.contains(sub) ? accentGold : Colors.grey.shade400,
                size: 22,
              ),
              onPressed: () => _toggleBookmark(sub, topic),
            ),
            const Icon(Icons.chevron_right_rounded, color: Colors.grey, size: 20),
          ],
        ),
        onTap: () => Navigator.push(context, MaterialPageRoute(
          builder: (_) => PdfViewerPage(
            filePath: _getAssetPath(sub, topic, "pdf"),
            subject: _t(topic),
            originalSubject: sub,
            lang: widget.lang,
          ),
        )),
      ),
    );
  }
}

class PdfViewerPage extends StatefulWidget {
  final String filePath;
  final String subject;
  final String originalSubject;
  final String lang;

  const PdfViewerPage({super.key, required this.filePath, required this.subject, required this.originalSubject, required this.lang});

  @override
  State<PdfViewerPage> createState() => _PdfViewerPageState();
}

class _PdfViewerPageState extends State<PdfViewerPage> {
  bool _isLoading = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        title: Text(widget.subject, style: const TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: const Color(0xFF1A237E),
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.file_download_outlined),
            onPressed: () async {
              try {
                if (Platform.isAndroid) await Permission.manageExternalStorage.request();
                Directory? dir = Directory('/storage/emulated/0/Download');
                if (!await dir.exists()) dir = await getExternalStorageDirectory();
                
                final data = await rootBundle.load(widget.filePath);
                final file = File('${dir!.path}/${widget.subject.replaceAll(' ', '_')}.pdf');
                await file.writeAsBytes(data.buffer.asUint8List());

                if (!mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                  content: Text(widget.lang == "English" ? "Saved to Downloads" : "බාගත කිරීම සාර්ථකයි"),
                  backgroundColor: const Color(0xFF1A237E),
                  behavior: SnackBarBehavior.floating,
                ));
              } catch (e) {
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Error: $e"), backgroundColor: Colors.redAccent));
              }
            },
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Stack(
        children: [
          SfPdfViewer.asset(
            widget.filePath,
            onDocumentLoaded: (details) => setState(() => _isLoading = false),
          ),
          if (_isLoading) const Center(child: CircularProgressIndicator(color: Color(0xFF1A237E))),
        ],
      ),
    );
  }
}