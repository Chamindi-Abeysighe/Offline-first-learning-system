import 'package:flutter/material.dart';

class LessonsOL extends StatelessWidget {
  final String lang;
  final List<String> subjects;

  const LessonsOL({super.key, required this.lang, required this.subjects});

  String _t(String eng, String sin) => lang == "English" ? eng : sin;

  final Color navy = const Color(0xFF1A237E);

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.all(25),
      itemCount: subjects.length,
      itemBuilder: (_, idx) {
        String subject = subjects[idx];
        return Container(
          margin: const EdgeInsets.only(bottom: 20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 8,
                offset: const Offset(0, 4),
              )
            ],
          ),
          child: ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
            title: Text(
              subject,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            subtitle: Text(
              _t("Click to view lessons", "පන්ති බැලීමට ක්ලික් කරන්න"),
              style: TextStyle(color: Colors.grey.shade600),
            ),
            trailing: Icon(Icons.arrow_forward_ios, color: navy),
            onTap: () {
              // TODO: open PDF lesson for this subject
            },
          ),
        );
      },
    );
  }
}