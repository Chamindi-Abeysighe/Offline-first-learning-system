import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';

class TeacherDataController extends ChangeNotifier {
  static final TeacherDataController _instance = TeacherDataController._internal();
  factory TeacherDataController() => _instance;
  TeacherDataController._internal();

  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Local caches to keep the UI snappy
  List<Map<String, dynamic>> materialsHistory = [];
  List<Map<String, dynamic>> quizHistory = [];

  // --- Statistics ---
  int get totalMaterials => materialsHistory.length;
  int get totalQuizzes => quizHistory.length;
  int get pendingCount => _countByStatus("Pending");
  int get acceptedCount => _countByStatus("Accepted");
  int get rejectedCount => _countByStatus("Rejected");

  int _countByStatus(String status) {
    int mCount = materialsHistory.where((i) => i['status'] == status).length;
    int qCount = quizHistory.where((i) => i['status'] == status).length;
    return mCount + qCount;
  }

  /// Fetches history and listens for status changes (Accepted/Rejected) in real-time
  void initListeners() {
    String? uid = _auth.currentUser?.uid;
    if (uid == null) return;

    // Listen to Materials collection
    _db.collection('Materials')
        .where('teacherId', isEqualTo: uid)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .listen((snap) {
      materialsHistory = snap.docs.map((doc) => {"id": doc.id, ...doc.data()}).toList();
      notifyListeners();
    });

    // Listen to Quizzes collection
    _db.collection('Quizzes')
        .where('teacherId', isEqualTo: uid)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .listen((snap) {
      quizHistory = snap.docs.map((doc) => {"id": doc.id, ...doc.data()}).toList();
      notifyListeners();
    });
  }

  /// Core Method: Handles both File Uploads (Materials) and Structured Data (Quizzes)
  Future<void> addContent(String collection, Map<String, dynamic> data, {File? file}) async {
    try {
      String? uid = _auth.currentUser?.uid;
      if (uid == null) throw Exception("User not authenticated");

      String? fileUrl;

      // 1. If it's a PDF/Word material, upload to Firebase Storage
      if (collection == "Materials" && file != null) {
        String filePath = 'uploads/$uid/${DateTime.now().millisecondsSinceEpoch}_${data['fileName']}';
        TaskSnapshot uploadTask = await _storage.ref().child(filePath).putFile(file);
        fileUrl = await uploadTask.ref.getDownloadURL();
      }

      // 2. Save to the specific Firestore collection (Quizzes or Materials)
      // This ensures Quizzes stay as data documents for the student app to read
      await _db.collection(collection).add({
        ...data,
        'teacherId': uid,
        'fileUrl': fileUrl, // Null for Quizzes
        'status': 'Pending',
        'createdAt': FieldValue.serverTimestamp(),
        'date': "${DateTime.now().day}/${DateTime.now().month}/${DateTime.now().year}",
      });
      
    } catch (e) {
      debugPrint("Upload Error: $e");
      rethrow;
    }
  }

  /// Deletes a document and its associated file if it exists
  Future<void> deleteContent(String docId, String collection, {String? fileUrl}) async {
    try {
      await _db.collection(collection).doc(docId).delete();

      if (fileUrl != null && fileUrl.isNotEmpty) {
        await _storage.refFromURL(fileUrl).delete();
      }
      notifyListeners();
    } catch (e) {
      debugPrint("Delete Error: $e");
    }
  }

  /// Update details (like topic or reason) without re-uploading files
  Future<void> updateContent(String docId, String collection, Map<String, dynamic> data) async {
    await _db.collection(collection).doc(docId).update({
      ...data,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }
}