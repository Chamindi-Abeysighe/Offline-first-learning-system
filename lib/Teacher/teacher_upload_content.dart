import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_application_1/Teacher/teacher_Dashboard.dart';
import 'package:flutter_application_1/Teacher/teacher_quiz_builder.dart';
import 'package:google_fonts/google_fonts.dart';
import 'dart:io';
import 'package:flutter/foundation.dart' show kIsWeb;

class UploadPage extends StatefulWidget {
  final String teacherId;
  const UploadPage({super.key, required this.teacherId});

  @override
  State<UploadPage> createState() => _UploadPageState();
}

class _UploadPageState extends State<UploadPage> {
  final _formKey = GlobalKey<FormState>();
  String? level, stream, subject, title, category, language, explanation;
  PlatformFile? selectedFile;
  String? fileUrl;
  bool _isUploading = false;

  final List<String> _levels = ["OL", "AL"];
  final List<String> _categories = ["Lesson", "Exam Paper", "Model Paper", "Quiz"];
  
  final Map<String, List<String>> _subjects = {
    "OL": ["Mathematics", "Science", "History", "English", "ICT"],
    "AL": ["Combined Maths", "Physics", "Chemistry", "Biology", "Accounting", "Econ", "ICT"]
  };

  // Logic remains identical to your original code
  Future<void> _pickFile() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: (category == "Lesson") ? ['pdf', 'docx'] : ['pdf'],
    );
    if (result != null) {
      setState(() {
        selectedFile = result.files.first;
        fileUrl = null;
      });
    }
  }

  Future<void> _processUpload() async {
    if (!_formKey.currentState!.validate()) return;
    if (selectedFile == null && category != "Quiz") {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please select a file first", style: TextStyle(fontSize: 16)))
      );
      return;
    }

    setState(() => _isUploading = true);

    try {
      String? finalUrl;
      if (category != "Quiz") {
        final ref = FirebaseStorage.instance.ref().child("uploads/${widget.teacherId}/${DateTime.now().millisecondsSinceEpoch}_${selectedFile!.name}");
        if (kIsWeb) {
          await ref.putData(selectedFile!.bytes!);
        } else {
          await ref.putFile(File(selectedFile!.path!));
        }
        finalUrl = await ref.getDownloadURL();
      }

      await FirebaseFirestore.instance
          .collection("materials")
          .doc(widget.teacherId)
          .collection("uploads")
          .add({
        "level": level,
        "stream": stream ?? "General",
        "subject": subject,
        "title": title,
        "category": category,
        "language": language,
        "explanation": explanation,
        "fileUrl": finalUrl,
        "createdAt": FieldValue.serverTimestamp(),
      });

      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => TeacherPortalRoot(teacherId: widget.teacherId, initialIndex: 0,)),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Error: $e", style: const TextStyle(fontSize: 16))));
    } finally {
      if (mounted) setState(() => _isUploading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA), // Slightly off-white for better contrast
      appBar: AppBar(
        title: Text("Create Content", 
          style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.bold, fontSize: 24)), // Larger AppBar Title
        elevation: 0,
        toolbarHeight: 80, // Taller AppBar
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
      ),
      body: _isUploading 
        ? Center(child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const CircularProgressIndicator(strokeWidth: 6), 
              const SizedBox(height: 24), 
              Text("Processing upload...", style: TextStyle(fontSize: 20, color: Colors.blueGrey[800]))
            ],
          ))
        : Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
              children: [
                _buildSectionTitle("General Information"),
                const SizedBox(height: 20),
                _buildDropdown("Academic Level", _levels, (val) {
                  setState(() {
                    level = val;
                    subject = null;
                  });
                }),
                if (level == "AL") ...[
                  const SizedBox(height: 20),
                  _buildDropdown("Stream", ["Science", "Commerce", "Arts", "Technology"], (val) => stream = val),
                ],
                const SizedBox(height: 20),
                if (level != null)
                  _buildDropdown("Subject", _subjects[level]!, (val) => subject = val),
                
                const SizedBox(height: 20),
                _buildTextField("Topic", (val) => title = val, Icons.title),
                
                const SizedBox(height: 20),
                _buildDropdown("Category", _categories, (val) => setState(() => category = val)),
                
                const SizedBox(height: 20),
                _buildDropdown("Instruction Language", ["English", "Sinhala"], (val) => language = val),
                
                const SizedBox(height: 20),
                _buildTextField("purpose of uploading(Describe here)", (val) => explanation = val, Icons.description, maxLines: 3),

                const SizedBox(height: 40),
                _buildSectionTitle("Content Attachment"), 
                const SizedBox(height: 20),

                if (category != "Quiz") _buildFilePickerArea(),
                if (category == "Quiz") _buildQuizNavigation(),
                
                const SizedBox(height: 48),
                if (category != "Quiz")
                  SizedBox(
                    height: 70, // Much larger button
                    child: ElevatedButton(
                      onPressed: _processUpload,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF1A237E),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        elevation: 4,
                      ),
                      child: const Text("Publish Resource", 
                        style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
                    ),
                  ),
              ],
            ),
          ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(title, 
      style: GoogleFonts.plusJakartaSans(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.blueGrey[900]));
  }

  Widget _buildTextField(String label, Function(String) onChanged, IconData icon, {int maxLines = 1}) {
    return TextFormField(
      maxLines: maxLines,
      style: const TextStyle(fontSize: 18), // Large input text
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(fontSize: 18),
        prefixIcon: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Icon(icon, size: 28),
        ),
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
        contentPadding: const EdgeInsets.all(20),
      ),
      validator: (val) => val == null || val.isEmpty ? "Required" : null,
      onChanged: onChanged,
    );
  }

  Widget _buildDropdown(String label, List<String> items, Function(String?) onChanged) {
    return DropdownButtonFormField<String>(
      style: const TextStyle(fontSize: 18, color: Colors.black), // Large dropdown text
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(fontSize: 18),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
      ),
      items: items.map((e) => DropdownMenuItem(value: e, child: Text(e, style: const TextStyle(fontSize: 18)))).toList(),
      onChanged: onChanged,
      validator: (value) => value == null ? 'Required' : null,
    );
  }

  Widget _buildFilePickerArea() {
    return InkWell(
      onTap: _pickFile,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 48, horizontal: 24),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.blueAccent.withOpacity(0.5), width: 2),
          borderRadius: BorderRadius.circular(16),
          color: Colors.white,
        ),
        child: Column(
          children: [
            Icon(Icons.cloud_upload_outlined, size: 60, color: Colors.blueAccent[700]),
            const SizedBox(height: 16),
            Text(selectedFile == null ? "Tap to select PDF/Doc" : selectedFile!.name,
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.blueAccent[700], fontWeight: FontWeight.bold, fontSize: 18)),
          ],
        ),
      ),
    );
  }

  Widget _buildQuizNavigation() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(color: Colors.orange[50], borderRadius: BorderRadius.circular(16)),
      child: Column(
        children: [
          Row(
            children: [
              const Icon(Icons.info_outline, color: Colors.orange, size: 32),
              const SizedBox(width: 16),
              const Expanded(child: Text("Quizzes are created using our interactive builder.", style: TextStyle(fontSize: 17))),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            height: 55,
            child: TextButton(
              onPressed: () {
                Navigator.push(context, MaterialPageRoute(builder: (_) => QuizBuilderPage(
                  teacherId: widget.teacherId,
                  metadata: {"level": level, "subject": subject, "title": title},
                )));
              },
              style: TextButton.styleFrom(backgroundColor: Colors.orange, foregroundColor: Colors.white),
              child: const Text("Launch Builder", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            ),
          )
        ],
      ),
    );
  }
}