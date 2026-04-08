class SubjectData {
  // ✅ Subjects with Sinhala display names and topics
  static const Map<String, Map<String, dynamic>> subjects = {
    "Maths": {
      "si": "ගණිතය",
      "topics": ["Algebra", "Geometry", "Statistics"],
    },
    "Science": {
      "si": "විද්‍යාව",
      "topics": ["Physics", "Chemistry", "Biology"],
    },
    "English": {
      "si": "ඉංග්‍රීසි",
      "topics": ["Grammar", "Vocabulary", "Comprehension"],
    },
    "Sinhala": {
      "si": "සිංහල",
      "topics": ["Grammar", "Literature"],
    },
    "History": {
      "si": "ඉතිහාසය",
      "topics": ["Ancient", "Modern"],
    },
    "Geography": {
      "si": "භූගෝලය",
      "topics": ["Maps", "Climate"],
    },
    "Civic Education": {
      "si": "සමාජ අධ්‍යාපනය",
      "topics": ["Rights", "Responsibilities"],
    },
    "Buddhism": {
      "si": "බුද්ධාගම",
      "topics": ["Teachings", "Practice"],
    },
    "Christianity": {
      "si": "ක්‍රිස්තියානි විශ්වාසය",
      "topics": ["Bible", "Church History"],
    },
    "Health Science": {
      "si": "සෞඛ්‍ය විද්‍යාව",
      "topics": ["Nutrition", "Hygiene"],
    },
    "Agriculture": {
      "si": "කෘෂිකර්මය",
      "topics": ["Crops", "Livestock"],
    },
    "Art": {
      "si": "චිත්‍රකලාව",
      "topics": ["Drawing", "Painting"],
    },
    "Drama": {
      "si": "නාට්‍ය",
      "topics": ["Acting", "Script Writing"],
    },
    "Technology": {
      "si": "තාක්ෂණය",
      "topics": ["IT Basics", "Coding"],
    },
  };

  /// Get display name based on language
  static String getName(String key, String lang) {
    if (lang == "English") return key;
    return subjects[key]?["si"] ?? key;
  }

  /// Get list of topics for a subject key
  static List<String> getTopics(String key) {
    return List<String>.from(subjects[key]?["topics"] ?? []);
  }
}