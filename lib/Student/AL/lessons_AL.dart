import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter_application_1/Student/database_helper.dart';
import 'package:syncfusion_flutter_pdfviewer/pdfviewer.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';

class LessonHubAL extends StatefulWidget {
  final String lang;
  final List<String> selectedSubjects;
  final int userId;

  const LessonHubAL({
    super.key,
    required this.lang,
    required this.selectedSubjects,
    required this.userId,
  });

  @override
  State<LessonHubAL> createState() => _LessonHubALState();
}

class _LessonHubALState extends State<LessonHubAL> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  AudioPlayer? _audioPlayer;
  String? _currentlyPlaying;
  String _searchQuery = "";
  List<String> _bookmarkedSubjects = [];
  
  // HCI Defined Colors
  final Color navyPrimary = const Color(0xFF1A237E);
  final Color accentAction = const Color(0xFFFFC107); // High contrast Amber
  final Color surfaceBg = const Color(0xFFF1F5F9); 

  final Map<String, List<String>> alSubjectTopics = {
    "Combined Mathematics": ["Pure Mathematics", "Applied Mathematics"],
    "Physics": ["Mechanics", "Waves", "Thermal", "Fields", "Electronics"],
    "Chemistry": ["Atomic Structure", "Organic", "Inorganic", "Industrial"],
    "Biology": ["Biochemistry", "Plant Biology", "Animal Biology", "Genetics"],
    "History": ["Sri Lankan History", "World History"],
  };

  final Map<String, String> translationMap = {
    "Combined Mathematics": "සංයුක්ත ගණිතය",
    "Physics": "භෞතික විද්‍යාව",
    "Chemistry": "රසායන විද්‍යාව",
    "Biology": "ජීව විද්‍යාව",
    "Pure Mathematics": "අභ්‍යුක්ත ගණිතය",
    "Applied Mathematics": "ප්‍රයුක්ත ගණිතය",
    "Mechanics": "යන්ත්‍ර විද්‍යාව",
  };

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _audioPlayer = AudioPlayer();
    _loadBookmarks();
    _audioPlayer!.onPlayerComplete.listen((event) => setState(() => _currentlyPlaying = null));
  }

  String _t(String text) => widget.lang == "Sinhala" ? (translationMap[text] ?? text) : text;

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
    if (ext == "pdf") return "assets/data/AL/Lessons/${subName}_${topicName}_${widget.lang.toLowerCase().substring(0, 2)}.pdf";
    return "assets/audio/${subName}_$topicName.mp3";
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: surfaceBg,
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
        borderRadius: const BorderRadius.vertical(bottom: Radius.circular(32)),
        boxShadow: [BoxShadow(color: navyPrimary.withOpacity(0.3), blurRadius: 10, offset: const Offset(0, 4))],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(widget.lang == "English" ? "Lessons Hub" : "පාඩම් මධ්‍යස්ථානය",
                  style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 26, color: Colors.white, letterSpacing: 0.5)),
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(color: Colors.white12, borderRadius: BorderRadius.circular(12)),
                child: const Icon(Icons.cloud_off_rounded, color: Colors.white70, size: 20),
              ),
            ],
          ),
          const SizedBox(height: 20),
          TextField(
            onChanged: (v) => setState(() => _searchQuery = v),
            style: const TextStyle(color: Colors.white),
            decoration: InputDecoration(
              hintText: widget.lang == "English" ? "Search lessons..." : "පාඩම් සොයන්න...",
              prefixIcon: const Icon(Icons.search_rounded, color: Colors.white70),
              filled: true,
              fillColor: Colors.white.withOpacity(0.12),
              contentPadding: const EdgeInsets.symmetric(vertical: 0),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
              hintStyle: const TextStyle(color: Colors.white54, fontSize: 15),
            ),
          ),
          const SizedBox(height: 10),
          TabBar(
            controller: _tabController,
            indicatorColor: accentAction,
            indicatorWeight: 4,
            indicatorSize: TabBarIndicatorSize.label,
            labelStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
            unselectedLabelColor: Colors.white54,
            tabs: [
              Tab(text: widget.lang == "English" ? "All" : "සියල්ල"),
              Tab(text: widget.lang == "English" ? "Bookmarks" : "ප්‍රියතම")
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMainContent(List<String> list) {
    final filtered = list.where((s) => s.toLowerCase().contains(_searchQuery.toLowerCase())).toList();

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
      itemCount: filtered.length,
      itemBuilder: (context, index) {
        String sub = filtered[index];
        List<String> topics = alSubjectTopics[sub] ?? ["General Introduction"];

        return Container(
          margin: const EdgeInsets.only(bottom: 16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 12, offset: const Offset(0, 4))],
          ),
          child: Theme(
            data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
            child: ExpansionTile(
              leading: CircleAvatar(
                backgroundColor: navyPrimary.withOpacity(0.1),
                child: Icon(Icons.auto_stories_rounded, color: navyPrimary, size: 20),
              ),
              title: Text(_t(sub), style: TextStyle(fontWeight: FontWeight.w800, color: navyPrimary, fontSize: 17)),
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
      decoration: BoxDecoration(border: Border(top: BorderSide(color: surfaceBg, width: 1))),
      child: ListTile(
        contentPadding: const EdgeInsets.fromLTRB(20, 4, 15, 4),
        title: Text(_t(topic), style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500, color: Colors.black87)),
        leading: InkWell(
          onTap: () async {
            if (isPlaying) {
              await _audioPlayer!.pause();
              setState(() => _currentlyPlaying = null);
            } else {
              await _audioPlayer!.play(AssetSource(audioPath.replaceFirst("assets/", "")));
              setState(() => _currentlyPlaying = audioPath);
            }
          },
          child: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: isPlaying ? accentAction : Colors.transparent,
              shape: BoxShape.circle,
              border: Border.all(color: accentAction, width: 1.5),
            ),
            child: Icon(
              isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded, 
              color: isPlaying ? Colors.black : accentAction, 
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
                size: 22, 
                color: _bookmarkedSubjects.contains(sub) ? accentAction : Colors.grey
              ),
              onPressed: () => _toggleBookmark(sub, topic),
            ),
            const Icon(Icons.chevron_right_rounded, color: Colors.grey),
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

  const PdfViewerPage({
    super.key, 
    required this.filePath, 
    required this.subject, 
    required this.originalSubject,
    required this.lang
  });

  @override
  State<PdfViewerPage> createState() => _PdfViewerPageState();
}

class _PdfViewerPageState extends State<PdfViewerPage> {
  final GlobalKey<SfPdfViewerState> _pdfViewerKey = GlobalKey();
  bool _isLoading = true;

  String _t(String eng, String sin) => widget.lang == "English" ? eng : sin;

  Future<void> _downloadPdf() async {
    try {
      if (Platform.isAndroid) await Permission.manageExternalStorage.request();

      String fileName = "${widget.originalSubject.trim().replaceAll(' ', '_')}_${widget.lang}.pdf";
      Directory? directory = Directory('/storage/emulated/0/Download');
      if (!await directory.exists()) directory = await getExternalStorageDirectory();

      final byteData = await rootBundle.load(widget.filePath);
      final file = File('${directory!.path}/$fileName');
      await file.writeAsBytes(byteData.buffer.asUint8List());

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(_t("Saved to Downloads folder", "බාගත කිරීම සාර්ථකයි")),
          behavior: SnackBarBehavior.floating,
          backgroundColor: const Color(0xFF1A237E),
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: $e"), backgroundColor: Colors.redAccent),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        title: Text(widget.subject, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
        backgroundColor: const Color(0xFF1A237E),
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.file_download_outlined),
            onPressed: _downloadPdf,
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Stack(
        children: [
          SfPdfViewer.asset(
            widget.filePath,
            key: _pdfViewerKey,
            onDocumentLoaded: (details) => setState(() => _isLoading = false),
          ),
          if (_isLoading)
            const Center(child: CircularProgressIndicator(color: Color(0xFF1A237E))),
        ],
      ),
    );
  }
}