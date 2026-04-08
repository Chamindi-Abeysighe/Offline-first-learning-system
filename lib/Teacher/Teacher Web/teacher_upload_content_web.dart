import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_application_1/Teacher/teacher_Dashboard.dart';
import 'package:flutter_application_1/Teacher/teacher_quiz_builder.dart';
import 'package:google_fonts/google_fonts.dart';
import 'dart:io';
import 'package:flutter/foundation.dart' show kIsWeb;

class UploadWebPage extends StatefulWidget {
  final String teacherId;
  const UploadWebPage({super.key, required this.teacherId});

  @override
  State<UploadWebPage> createState() => _UploadWebPageState();
}

class _UploadWebPageState extends State<UploadWebPage> {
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
    // Determine if we are on a desktop-sized screen
    final bool isDesktop = MediaQuery.of(context).size.width > 900;

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC), // Modern slate background
      appBar: isDesktop ? null : AppBar(
        title: Text("Create Content", style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
      ),
      body: _isUploading 
        ? Center(child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const CircularProgressIndicator(strokeWidth: 4, color: Color(0xFF1A237E)), 
              const SizedBox(height: 24), 
              Text("Uploading your resource...", style: GoogleFonts.inter(fontSize: 18, color: Colors.blueGrey[800]))
            ],
          ))
        : SingleChildScrollView(
            child: Center(
              child: Container(
                constraints: BoxConstraints(maxWidth: isDesktop ? 800 : double.infinity),
                padding: EdgeInsets.symmetric(horizontal: isDesktop ? 40 : 20, vertical: 40),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildHeader(isDesktop),
                      const SizedBox(height: 32),
                      
                      // --- Main Form Card ---
                      Container(
                        padding: const EdgeInsets.all(32),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: [
                            BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 20, offset: const Offset(0, 10))
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildSectionTitle("General Details"),
                            const SizedBox(height: 24),
                            _buildDropdown("Academic Level", _levels, (val) {
                              setState(() {
                                level = val;
                                subject = null;
                              });
                            }),
                            const SizedBox(height: 20),
                            if (level == "AL") ...[
                              _buildDropdown("Stream", ["Science", "Commerce", "Arts", "Technology"], (val) => stream = val),
                              const SizedBox(height: 20),
                            ],
                            if (level != null) ...[
                              _buildDropdown("Subject", _subjects[level]!, (val) => subject = val),
                              const SizedBox(height: 20),
                            ],
                            _buildTextField("Topic Title", (val) => title = val, Icons.title_rounded),
                            const SizedBox(height: 20),
                            _buildDropdown("Content Category", _categories, (val) => setState(() => category = val)),
                            const SizedBox(height: 20),
                            _buildDropdown("Language", ["English", "Sinhala"], (val) => language = val),
                            const SizedBox(height: 20),
                            _buildTextField("Brief Description", (val) => explanation = val, Icons.notes_rounded, maxLines: 3),
                          ],
                        ),
                      ),
                      
                      const SizedBox(height: 32),
                      
                      // --- Attachment Card ---
                      _buildSectionTitle("Content Attachment"),
                      const SizedBox(height: 16),
                      if (category != "Quiz") _buildFilePickerArea(),
                      if (category == "Quiz") _buildQuizNavigation(),
                      
                      const SizedBox(height: 48),
                      
                      // --- Submit Button ---
                      if (category != "Quiz")
                        SizedBox(
                          width: double.infinity,
                          height: 64,
                          child: ElevatedButton(
                            onPressed: _processUpload,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF1E293B), // Professional Dark Slate
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                              elevation: 0,
                            ),
                            child: Text("Publish to Dashboard", 
                              style: GoogleFonts.inter(fontSize: 18, fontWeight: FontWeight.w600)),
                          ),
                        ),
                      const SizedBox(height: 20),
                    ],
                  ),
                ),
              ),
            ),
          ),
    );
  }

  Widget _buildHeader(bool isDesktop) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text("Create Content", 
          style: GoogleFonts.plusJakartaSans(fontSize: 32, fontWeight: FontWeight.w800, color: const Color(0xFF1E293B))),
        const SizedBox(height: 8),
        Text("Upload lessons, papers, or create interactive quizzes for your students.", 
          style: GoogleFonts.inter(fontSize: 16, color: Colors.blueGrey[500])),
      ],
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(title, 
      style: GoogleFonts.plusJakartaSans(fontSize: 18, fontWeight: FontWeight.bold, color: const Color(0xFF334155)));
  }

  Widget _buildTextField(String label, Function(String) onChanged, IconData icon, {int maxLines = 1}) {
    return TextFormField(
      maxLines: maxLines,
      style: GoogleFonts.inter(fontSize: 16),
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: Colors.blueGrey[300]),
        filled: true,
        fillColor: const Color(0xFFF1F5F9),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
        contentPadding: const EdgeInsets.all(18),
      ),
      validator: (val) => val == null || val.isEmpty ? "Required field" : null,
      onChanged: onChanged,
    );
  }

  Widget _buildDropdown(String label, List<String> items, Function(String?) onChanged) {
    return DropdownButtonFormField<String>(
      style: GoogleFonts.inter(fontSize: 16, color: Colors.black),
      decoration: InputDecoration(
        labelText: label,
        filled: true,
        fillColor: const Color(0xFFF1F5F9),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
        contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
      ),
      items: items.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
      onChanged: onChanged,
      validator: (value) => value == null ? 'Required selection' : null,
    );
  }

  Widget _buildFilePickerArea() {
    bool hasFile = selectedFile != null;
    return InkWell(
      onTap: _pickFile,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(40),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: hasFile ? Colors.green : Colors.blueAccent.withOpacity(0.2), width: 2),
        ),
        child: Column(
          children: [
            Icon(hasFile ? Icons.check_circle_rounded : Icons.cloud_upload_rounded, 
                 size: 48, color: hasFile ? Colors.green : Colors.blueAccent),
            const SizedBox(height: 16),
            Text(hasFile ? selectedFile!.name : "Click to select a document (PDF/Doc)",
              textAlign: TextAlign.center,
              style: GoogleFonts.inter(color: Colors.blueGrey[700], fontWeight: FontWeight.w600, fontSize: 16)),
          ],
        ),
      ),
    );
  }

  Widget _buildQuizNavigation() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: const Color(0xFFFEF3C7), // Soft amber for quiz info
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.amber.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          Row(
            children: [
              const Icon(Icons.auto_awesome_rounded, color: Colors.amber, size: 32),
              const SizedBox(width: 16),
              Expanded(child: Text("Interactive Quiz mode selected. Use the builder to create questions.", 
                  style: GoogleFonts.inter(fontSize: 15, fontWeight: FontWeight.w500, color: Colors.amber[900]))),
            ],
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            height: 50,
            child: TextButton(
              onPressed: () {
                Navigator.push(context, MaterialPageRoute(builder: (_) => QuizBuilderPage(
                  teacherId: widget.teacherId,
                  metadata: {"level": level, "subject": subject, "title": title},
                )));
              },
              style: TextButton.styleFrom(
                backgroundColor: Colors.amber[600], 
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: const Text("Launch Quiz Builder", style: TextStyle(fontWeight: FontWeight.bold)),
            ),
          )
        ],
      ),
    );
  }
}