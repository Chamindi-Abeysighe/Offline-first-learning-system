import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:file_picker/file_picker.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

class TeacherUploadPage extends StatefulWidget {
  const TeacherUploadPage({super.key});

  @override
  State<TeacherUploadPage> createState() => _TeacherUploadPageState();
}

class _TeacherUploadPageState extends State<TeacherUploadPage> {
  final _topicController = TextEditingController();
  String? selectedLevel;
  String? selectedStream;
  String? selectedSubject;
  PlatformFile? pickedFile;
  UploadTask? uploadTask;
  bool isSaving = false;

  final List<String> levels = ['O/L', 'A/L'];
  final List<String> streams = ['Combined Maths', 'Biology', 'Commerce', 'Arts', 'Technology'];
  final List<String> subjects = ['Mathematics', 'Science', 'English', 'Physics', 'Chemistry', 'Accounting'];

  // --- HELPER: CLEAN NAMES FOR FOLDERS ---
  String _prepareDir(String? input) {
    if (input == null) return "General";
    return input.replaceAll(' ', '').replaceAll('/', '');
  }

  // --- 1. DUPLICATE CHECK ---
  Future<bool> _checkDuplicate(String path) async {
    try {
      await FirebaseStorage.instance.ref().child(path).getDownloadURL();
      return true; // File exists
    } catch (e) {
      return false; // File doesn't exist
    }
  }

  // --- 2. UPLOAD PROCESS ---
  Future<void> startProcess() async {
    if (pickedFile == null || selectedLevel == null || selectedSubject == null || _topicController.text.isEmpty) {
      _showSnack("Please fill all fields and select a file.");
      return;
    }

    // RENAME LOGIC: Use exactly the topic entered
    String topicFilename = _topicController.text.trim().replaceAll(' ', '_');
    String finalFileName = "$topicFilename.pdf";

    // FOLDER ROUTING
    String levelDir = _prepareDir(selectedLevel);
    String streamDir = (selectedLevel == 'A/L' ? _prepareDir(selectedStream) : 'General');
    String subjectDir = _prepareDir(selectedSubject);

    // Final Path: files/AL/Maths/Physics/TopicName.pdf
    String storagePath = 'files/$levelDir/$streamDir/$subjectDir/$finalFileName';

    // Duplicate Check
    bool exists = await _checkDuplicate(storagePath);
    if (exists) {
      bool? proceed = await _showReplaceDialog(finalFileName);
      if (proceed != true) return;
    }

    _uploadFile(storagePath, finalFileName);
  }

  Future<void> _uploadFile(String path, String name) async {
    setState(() => isSaving = true);
    try {
      final ref = FirebaseStorage.instance.ref().child(path);

      if (kIsWeb) {
        uploadTask = ref.putData(pickedFile!.bytes!);
      } else {
        uploadTask = ref.putFile(File(pickedFile!.path!));
      }

      final snapshot = await uploadTask!.whenComplete(() {});
      final url = await snapshot.ref.getDownloadURL();

      // Store in Firestore
      await FirebaseFirestore.instance.collection("TeacherResources").add({
        'topic': _topicController.text.trim(),
        'level': selectedLevel,
        'stream': selectedLevel == 'A/L' ? selectedStream : 'General',
        'subject': selectedSubject,
        'fileUrl': url,
        'fileName': name,
        'storagePath': path,
        'uploadedAt': Timestamp.now(),
      });

      _showSnack("Uploaded successfully as $name");
      _reset();
    } catch (e) {
      _showSnack("Error: $e");
    } finally {
      setState(() => isSaving = false);
    }
  }

  // --- UI COMPONENTS ---
  void _reset() => setState(() { pickedFile = null; _topicController.clear(); uploadTask = null; });

  void _showSnack(String m) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(m)));

  Future<bool?> _showReplaceDialog(String name) {
    return showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text("Overwrite File?"),
        content: Text("A file named '$name' already exists in this folder."),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: const Text("Cancel")),
          ElevatedButton(onPressed: () => Navigator.pop(c, true), child: const Text("Replace")),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(title: const Text("Teacher Portal: File Router"), centerTitle: true),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Container(
            constraints: const BoxConstraints(maxWidth: 600),
            padding: const EdgeInsets.all(32),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 15)],
            ),
            child: Column(
              children: [
                const Text("Set Folder Path & File Name", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                const SizedBox(height: 25),
                _drop("Level", levels, selectedLevel, (v) => setState(() { selectedLevel = v; selectedStream = null; })),
                const SizedBox(height: 15),
                if (selectedLevel == 'A/L') ...[
                  _drop("Stream", streams, selectedStream, (v) => setState(() => selectedStream = v)),
                  const SizedBox(height: 15),
                ],
                _drop("Subject", subjects, selectedSubject, (v) => setState(() => selectedSubject = v)),
                const SizedBox(height: 15),
                TextField(
                  controller: _topicController,
                  decoration: _input("Enter Topic (This will be the File Name)"),
                ),
                const SizedBox(height: 25),
                _filePickerZone(),
                const SizedBox(height: 25),
                if (uploadTask != null) _progress(),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: isSaving ? null : startProcess,
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.indigo, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                    child: isSaving ? const CircularProgressIndicator(color: Colors.white) : const Text("Rename & Upload", style: TextStyle(color: Colors.white)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _drop(String l, List<String> i, String? v, Function(String?) oc) => DropdownButtonFormField(
    value: v, decoration: _input(l), items: i.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(), onChanged: oc,
  );

  InputDecoration _input(String l) => InputDecoration(labelText: l, border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)));

  Widget _filePickerZone() => InkWell(
    onTap: () async {
      final r = await FilePicker.platform.pickFiles(type: FileType.custom, allowedExtensions: ['pdf']);
      if (r != null) setState(() => pickedFile = r.files.first);
    },
    child: Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(color: Colors.grey[50], border: Border.all(color: Colors.indigo.withOpacity(0.2)), borderRadius: BorderRadius.circular(12)),
      child: Column(children: [
        const Icon(Icons.description_outlined, color: Colors.indigo),
        Text(pickedFile == null ? "Select PDF" : pickedFile!.name, style: const TextStyle(fontWeight: FontWeight.bold)),
      ]),
    ),
  );

  Widget _progress() => StreamBuilder<TaskSnapshot>(
    stream: uploadTask?.snapshotEvents,
    builder: (c, s) {
      if (s.hasData) {
        final p = s.data!.bytesTransferred / s.data!.totalBytes;
        return Padding(padding: const EdgeInsets.only(bottom: 15), child: LinearProgressIndicator(value: p));
      }
      return const SizedBox();
    },
  );
}