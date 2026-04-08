import 'package:flutter/material.dart';
import 'package:syncfusion_flutter_pdfviewer/pdfviewer.dart';

class ExamsAndModelPapersOL extends StatefulWidget {
  final String lang;
  final List<String> selectedSubjects;

  const ExamsAndModelPapersOL({
    super.key,
    required this.lang,
    required this.selectedSubjects,
    required List<dynamic> subjects,
    required int userId,
  });

  @override
  State<ExamsAndModelPapersOL> createState() => _ExamsAndModelPapersPageState();
}

class _ExamsAndModelPapersPageState extends State<ExamsAndModelPapersOL>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  
  // Refined Color Palette
  final Color primaryIndigo = const Color(0xFF1A237E);
  final Color accentBlue = const Color(0xFF2196F3);
  final Color bgColor = const Color(0xFFF8FAFC); // Softer off-white

  final Map<String, String> _subSI = {
    "Mathematics": "ගණිතය",
    "Science": "විද්‍යාව",
    "History": "ඉතිහාසය",
    "English": "ඉංග්‍රීසි",
    "Sinhala": "සිංහල",
    "Religion": "ආගම",
    "ICT": "තොරතුරු තාක්ෂණය",
    "Geography": "භූගෝල විද්‍යාව",
  };

  String _t(String eng, String sin) => widget.lang == "English" ? eng : sin;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgColor,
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
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(25, 50, 25, 25),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [primaryIndigo, const Color(0xFF283593)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(32),
          bottomRight: Radius.circular(32),
        ),
        boxShadow: [
          BoxShadow(
            color: primaryIndigo.withOpacity(0.3),
            blurRadius: 15,
            offset: const Offset(0, 8),
          )
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _t("Study Vault", "අධ්‍යයන එකතුව"),
                    style: TextStyle(
                        color: Colors.white.withOpacity(0.7),
                        fontSize: 14,
                        letterSpacing: 1.1,
                        fontWeight: FontWeight.w500),
                  ),
                  Text(
                    _t("Question Papers", "ප්‍රශ්න පත්‍ර"),
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 28,
                        fontWeight: FontWeight.w900),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.15),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.menu_book_rounded, color: Colors.white, size: 24),
              )
            ],
          ),
          const SizedBox(height: 25),
          Container(
            height: 50,
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: Colors.black.withOpacity(0.2),
              borderRadius: BorderRadius.circular(16),
            ),
            child: TabBar(
              controller: _tabController,
              indicator: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
              ),
              labelColor: primaryIndigo,
              unselectedLabelColor: Colors.white.withOpacity(0.8),
              labelStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
              indicatorSize: TabBarIndicatorSize.tab,
              dividerColor: Colors.transparent,
              tabs: [
                Tab(text: _t("Past Papers", "පසුගිය විභාග")),
                Tab(text: _t("Model Papers", "ආදර්ශ පත්‍ර")),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPaperList({required bool isModel}) {
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 30),
      physics: const BouncingScrollPhysics(),
      itemCount: widget.selectedSubjects.length,
      itemBuilder: (context, index) {
        String sub = widget.selectedSubjects[index];
        String displayName = widget.lang == "English" ? sub : (_subSI[sub] ?? sub);

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 25, bottom: 15, left: 8),
              child: Row(
                children: [
                  Container(
                    width: 4,
                    height: 20,
                    decoration: BoxDecoration(
                      color: accentBlue,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    displayName,
                    style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        color: primaryIndigo.withOpacity(0.8)),
                  ),
                ],
              ),
            ),
            _buildPaperCard(sub, isModel ? _t("Model Paper 01", "ආදර්ශ ප්‍රශ්න පත්‍රය 01") : "2023 ${_t('Final Exam', 'විභාග පත්‍රය')}", isModel, "1"),
            _buildPaperCard(sub, isModel ? _t("Model Paper 02", "ආදර්ශ ප්‍රශ්න පත්‍රය 02") : "2022 ${_t('Final Exam', 'විභාග පත්‍රය')}", isModel, "2"),
          ],
        );
      },
    );
  }

  Widget _buildPaperCard(String sub, String paperTitle, bool isModel, String suffix) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.grey.withOpacity(0.1)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 10,
            offset: const Offset(0, 4),
          )
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: () => _openPaper(sub, paperTitle, suffix),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    color: Colors.red.withOpacity(0.08),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Icon(Icons.picture_as_pdf_rounded, color: Colors.redAccent, size: 26),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        paperTitle,
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Color(0xFF1E293B)),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _t("Tap to start learning", "ඉගෙනීම ආරම්භ කිරීමට තට්ටු කරන්න"),
                        style: TextStyle(fontSize: 13, color: Colors.blueGrey.shade400),
                      ),
                    ],
                  ),
                ),
                Icon(Icons.chevron_right_rounded, color: Colors.grey.shade400),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _openPaper(String sub, String title, String suffix) {
    String fileName = "${sub.trim()}_$suffix";
    String path = "assets/data/OL/Past_Papers/${widget.lang}/$fileName.pdf";

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => PaperViewerPage(filePath: path, title: title, primaryColor: primaryIndigo),
      ),
    );
  }
}

class PaperViewerPage extends StatelessWidget {
  final String filePath;
  final String title;
  final Color primaryColor;

  const PaperViewerPage({super.key, required this.filePath, required this.title, required this.primaryColor});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(title, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.bookmark_outline_rounded),
            onPressed: () {}, 
          ),
        ],
      ),
      body: SfPdfViewer.asset(
        filePath,
        enableDoubleTapZooming: true,
      ),
    );
  }
}