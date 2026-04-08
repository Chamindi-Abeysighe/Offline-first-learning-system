import 'package:flutter/material.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter_application_1/Teacher/teacher_history.dart';
import 'package:flutter_pdfview/flutter_pdfview.dart';
import 'dart:io';

class FileUploadPage extends StatefulWidget {
  final String teacherId;
  final Map<String, dynamic> metadata;

  const FileUploadPage({
    super.key,
    required this.teacherId,
    required this.metadata,
    required String lang,
  });

  @override
  State<FileUploadPage> createState() => _FileUploadPageState();
}

class _FileUploadPageState extends State<FileUploadPage> {
  String? fileUrl;
  PlatformFile? selectedFile;

  Future<void> _pickFile() async {
    FileType fileType = FileType.any;
    List<String>? allowedExtensions;

    switch (widget.metadata["category"]) {
      case "Exam Paper":
      case "Model Paper":
        fileType = FileType.custom;
        allowedExtensions = ["pdf"];
        break;
      case "Lesson":
        fileType = FileType.custom;
        allowedExtensions = ["pdf", "docx"];
        break;
      default:
        fileType = FileType.any;
    }

    final result = await FilePicker.platform.pickFiles(
      type: fileType,
      allowedExtensions: allowedExtensions,
    );

    if (result != null && mounted) {
      selectedFile = result.files.first;
      final ref = FirebaseStorage.instance.ref().child(
        "uploads/${selectedFile!.name}",
      );
      await ref.putData(selectedFile!.bytes!);
      fileUrl = await ref.getDownloadURL();
      setState(() {});
    }
  }

  Future<void> _upload() async {
    await FirebaseFirestore.instance
        .collection("materials")
        .doc(widget.teacherId)
        .collection("uploads")
        .add({
          ...widget.metadata,
          "fileUrl": fileUrl,
          "createdAt": Timestamp.now(),
        });

    if (mounted) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => HistoryPage(teacherId: widget.teacherId),
        ),
      );
    }
  }

  Widget _buildPreviewCard() {
    if (selectedFile == null) return const SizedBox();

    final ext = selectedFile!.extension?.toLowerCase();
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 10, horizontal: 16),
      child: ListTile(
        leading: Icon(
          ext == "pdf" ? Icons.picture_as_pdf : Icons.insert_drive_file,
          color: ext == "pdf" ? Colors.red : Colors.blue,
        ),
        title: Text(selectedFile!.name),
        subtitle: Text("Tap to preview"),
        onTap: () {
          if (ext == "pdf" && selectedFile!.path != null) {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => Scaffold(
                  appBar: AppBar(title: Text(selectedFile!.name)),
                  body: PDFView(filePath: selectedFile!.path!),
                ),
              ),
            );
          } else {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text("Preview not supported for this file type"),
              ),
            );
          }
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Upload File")),
      body: Column(
        children: [
          const SizedBox(height: 20),
          ElevatedButton(onPressed: _pickFile, child: const Text("Pick File")),
          _buildPreviewCard(),
          const Spacer(),
          ElevatedButton(
            onPressed: fileUrl != null ? _upload : null,
            child: const Text("Upload"),
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }
}
