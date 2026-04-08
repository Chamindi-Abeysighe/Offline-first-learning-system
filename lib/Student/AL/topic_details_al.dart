import 'package:flutter/material.dart';

class TopicDetailAL extends StatelessWidget {
  final String subjectName;
  final String topicName;
  final String lang;

  const TopicDetailAL({super.key, required this.subjectName, required this.topicName, required this.lang});

  @override
  Widget build(BuildContext context) {
    bool isEng = lang == "English";

    return Scaffold(
      appBar: AppBar(title: Text(topicName)), // Show topic in title
      body: Column(
        children: [
          // Subject indicator for context (HCI Feedback)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Text(subjectName, style: TextStyle(color: Colors.indigo.shade300, fontWeight: FontWeight.bold)),
          ),
          
          // Audio Player
          _buildAudioPlayer(isEng),

          // PDF Placeholder
          Expanded(child: _buildPDFPlaceholder(isEng)),

          // Download Button
          _buildDownloadButton(isEng, context),
        ],
      ),
    );
  }

  Widget _buildAudioPlayer(bool isEng) {
    return Container(
      margin: const EdgeInsets.all(20),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(color: Colors.indigo.shade50, borderRadius: BorderRadius.circular(15)),
      child: Row(
        children: [
          const Icon(Icons.play_circle_fill, size: 45, color: Colors.indigo),
          const SizedBox(width: 15),
          Text(isEng ? "Play Lesson Audio" : "පාඩම් ශ්‍රව්‍ය ප්ලේ කරන්න"),
        ],
      ),
    );
  }

  Widget _buildPDFPlaceholder(bool isEng) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      decoration: BoxDecoration(color: Colors.grey.shade100, border: Border.all(color: Colors.grey.shade300)),
      child: Center(child: Icon(Icons.picture_as_pdf, size: 80, color: Colors.redAccent)),
    );
  }

  Widget _buildDownloadButton(bool isEng, BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: SizedBox(
        width: double.infinity, height: 60,
        child: ElevatedButton.icon(
          icon: const Icon(Icons.download),
          label: Text(isEng ? "Download Topic PDF" : "මෙම ඒකකය බාගන්න"),
          style: ElevatedButton.styleFrom(backgroundColor: Colors.indigo, foregroundColor: Colors.white),
          onPressed: () => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(isEng ? "Downloading..." : "බාගත වෙමින්..."))),
        ),
      ),
    );
  }
}