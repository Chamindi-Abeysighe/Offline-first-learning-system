import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_application_1/Teacher/teacher_quiz_model.dart';

class QuizService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  Future<void> uploadFullQuiz({
    required String subject,
    required String topic,
    required String level,
    required List<QuizQuestion> questions,
  }) async {
    try {
      String? uid = _auth.currentUser?.uid;
      if (uid == null) throw Exception("User not logged in");

      // Convert our list of objects into a list of maps for Firestore
      List<Map<String, dynamic>> questionData = 
          questions.map((q) => q.toMap()).toList();

      await _db.collection('Quizzes').add({
        'teacherId': uid,
        'subject': subject,
        'topic': topic,
        'level': level,
        'questions': questionData,
        'status': 'Pending',
        'createdAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      throw Exception("Firestore Error: $e");
    }
  }
}