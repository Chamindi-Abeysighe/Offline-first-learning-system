import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:syncfusion_flutter_pdfviewer/pdfviewer.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';

class ExamsAndModelPapersAL extends StatefulWidget {
  final String lang;
  final List<String> selectedSubjects;
  final int userId;

  const ExamsAndModelPapersAL({
    super.key,
    required this.lang,
    required this.selectedSubjects,
    required this.userId,
    required List<dynamic> subjects,
  });

  @override
  State<ExamsAndModelPapersAL> createState() => _ExamsAndModelPapersALState();
}

class _ExamsAndModelPapersALState extends State<ExamsAndModelPapersAL> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  String _searchQuery = "";
  
  // HCI Optimized Blue Palette
  final Color alPrimaryColor = const Color(0xFF1A237E); // Deep Indigo
  final Color alAccentColor = const Color(0xFF0D47A1);  // Royal Blue
  final Color activeBlue = const Color(0xFF00B0FF);     // Sky Blue Accent
  final Color surfaceLight = const Color(0xFFF8FAFC);   // Soft Slate Background

  final Map<String, String> subjectMap = {
    "Combined Maths": "සංයුක්ත ගණිතය", "Physics": "භෞතික විද්‍යාව", "Chemistry": "රසායන විද්‍යාව",
    "Biology": "ජීව විද්‍යාව", "Agricultural Science": "කෘෂි විද්‍යාව", "ICT": "තොරතුරු තාක්ෂණය",
    "Accounting": "ගිණුම්කරණය", "Business Studies": "ව්‍යාපාර අධ්‍යයනය", "Economics": "ආර්ථික විද්‍යාව",
  };

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  String _t(String text) => widget.lang == "Sinhala" ? (subjectMap[text] ?? text) : text;
  String _trans(String eng, String sin) => widget.lang == "English" ? eng : sin;

  String _getPaperPath(String sub, String type, String year) {
    String subName = sub.trim().toLowerCase().replaceAll(' ', '_');
    return "assets/data/AL/Papers/${subName}_${type}_$year.pdf";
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
                _buildPaperList(isModel: false),
                _buildPaperList(isModel: true),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 50, 20, 10),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [alPrimaryColor, alAccentColor],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: const BorderRadius.vertical(bottom: Radius.circular(30)),
        boxShadow: [
          BoxShadow(color: alPrimaryColor.withOpacity(0.2), blurRadius: 15, offset: const Offset(0, 8))
        ],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(_trans("OFFLINE EXAM PORTAL", "නොබැඳි විභාග"),
                      style: TextStyle(color: activeBlue.withOpacity(0.8), fontWeight: FontWeight.bold, fontSize: 12, letterSpacing: 1.5)),
                  Text(_trans("Exams & Papers", "විභාග සහ පත්‍රිකා"),
                      style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 24, color: Colors.white)),
                ],
              ),
              const CircleAvatar(
                backgroundColor: Colors.white12,
                child: Icon(Icons.auto_awesome_motion_rounded, color: Colors.white, size: 22),
              ),
            ],
          ),
          const SizedBox(height: 20),
          TextField(
            onChanged: (v) => setState(() => _searchQuery = v),
            style: const TextStyle(color: Colors.white),
            decoration: InputDecoration(
              hintText: _trans("Search subject or year...", "විෂය හෝ වසර සොයන්න..."),
              prefixIcon: const Icon(Icons.search_rounded, color: Colors.white70),
              filled: true,
              fillColor: Colors.white.withOpacity(0.1),
              contentPadding: const EdgeInsets.symmetric(vertical: 0),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
              hintStyle: const TextStyle(color: Colors.white54, fontSize: 14),
            ),
          ),
          const SizedBox(height: 15),
          TabBar(
            controller: _tabController,
            indicatorColor: activeBlue,
            indicatorWeight: 4,
            indicatorSize: TabBarIndicatorSize.label,
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white54,
            labelStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
            tabs: [
              Tab(text: _trans("Past Papers", "පසුගිය විභාග")),
              Tab(text: _trans("Model Papers", "ආදර්ශ පත්‍ර"))
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPaperList({required bool isModel}) {
    final filtered = widget.selectedSubjects
        .where((s) => s.toLowerCase().contains(_searchQuery.toLowerCase()))
        .toList();

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 25),
      itemCount: filtered.length,
      itemBuilder: (context, index) {
        String sub = filtered[index];
        return Padding(
          padding: const EdgeInsets.only(bottom: 25),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(left: 4, bottom: 12),
                child: Text(_t(sub).toUpperCase(), 
                  style: TextStyle(color: alPrimaryColor, fontWeight: FontWeight.w900, letterSpacing: 1.0, fontSize: 13)),
              ),
              _buildPaperCard(sub, "2023", isModel),
              _buildPaperCard(sub, "2022", isModel),
            ],
          ),
        );
      },
    );
  }

  Widget _buildPaperCard(String sub, String year, bool isModel) {
    String type = isModel ? "modelpaper" : "pastpaper";
    String title = isModel ? "$year Model Paper" : "$year Past Paper";

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.black.withOpacity(0.04)),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10, offset: const Offset(0, 4))],
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
        leading: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(color: const Color(0xFFE3F2FD), borderRadius: BorderRadius.circular(12)),
          child: Icon(Icons.article_rounded, color: alAccentColor, size: 24),
        ),
        title: Text(title, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: alPrimaryColor)),
        subtitle: Text(_trans("Tap to open document", "ලේඛනය විවෘත කිරීමට තට්ටු කරන්න"), style: TextStyle(fontSize: 12, color: Colors.grey.shade500)),
        trailing: Icon(Icons.arrow_forward_ios_rounded, color: Colors.grey.shade300, size: 18),
        onTap: () => Navigator.push(context, MaterialPageRoute(
          builder: (_) => ALViewerPage(
            filePath: _getPaperPath(sub, type, year),
            title: "${_t(sub)} - $year",
            originalSubject: sub,
            lang: widget.lang,
          ),
        )),
      ),
    );
  }
}

class ALViewerPage extends StatefulWidget {
  final String filePath;
  final String title;
  final String originalSubject;
  final String lang;

  const ALViewerPage({super.key, required this.filePath, required this.title, required this.originalSubject, required this.lang});

  @override
  State<ALViewerPage> createState() => _ALViewerPageState();
}

class _ALViewerPageState extends State<ALViewerPage> {
  bool _isLoading = true;

  Future<void> _downloadFile() async {
    try {
      if (Platform.isAndroid) await Permission.manageExternalStorage.request();
      
      String fileName = "${widget.title.replaceAll(' ', '_')}.pdf";
      Directory? dir = Directory('/storage/emulated/0/Download');
      if (!await dir.exists()) dir = await getExternalStorageDirectory();

      final data = await rootBundle.load(widget.filePath);
      final file = File('${dir!.path}/$fileName');
      await file.writeAsBytes(data.buffer.asUint8List());

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(widget.lang == "English" ? "File saved to Downloads" : "බාගත කිරීම සාර්ථකයි"),
        behavior: SnackBarBehavior.floating,
        backgroundColor: const Color(0xFF0D47A1),
      ));
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Error: $e"), backgroundColor: Colors.redAccent));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        title: Text(widget.title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        backgroundColor: const Color(0xFF1A237E),
        foregroundColor: Colors.white,
        actions: [
          IconButton(icon: const Icon(Icons.file_download_outlined), onPressed: _downloadFile),
          const SizedBox(width: 8),
        ],
      ),
      body: Stack(
        children: [
          SfPdfViewer.asset(
            widget.filePath,
            onDocumentLoaded: (d) => setState(() => _isLoading = false),
          ),
          if (_isLoading) const Center(child: CircularProgressIndicator(color: Color(0xFF0D47A1))),
        ],
      ),
    );
  }
}