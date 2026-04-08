import 'dart:convert';
import 'package:flutter/services.dart';

class ContentService {
  Future<List<String>> getTopics(String subject) async {
    final data = await _loadJson(subject);
    if (data.isEmpty) return [];
    final topicsMap = data['topics'] as Map<String, dynamic>? ?? {};
    return topicsMap.keys.toList();
  }

  Future<List<Map<String, dynamic>>> getQuestions(String subject, String topic) async {
    final data = await _loadJson(subject);
    final topicsMap = data['topics'] as Map<String, dynamic>? ?? {};
    final qList = topicsMap[topic] as List<dynamic>? ?? [];
    return List<Map<String, dynamic>>.from(qList);
  }

  Future<Map<String, dynamic>> _loadJson(String subject) async {
    try {
      final jsonStr = await rootBundle.loadString('assets/quiz/$subject.json');
      return json.decode(jsonStr);
    } catch (e) {
      print("Error loading $subject.json: $e");
      return {};
    }
  }
}