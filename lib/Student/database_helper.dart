import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DBHelper {
  static final DBHelper _instance = DBHelper._internal();
  factory DBHelper() => _instance;
  DBHelper._internal();

  Database? _db;

  Future<Database> get database async {
    if (_db != null) return _db!;
    _db = await _initDB();
    return _db!;
  }

  Future<Database> _initDB() async {
    String path = join(await getDatabasesPath(), 'student_app.db');
    return await openDatabase(
      path,
      version: 4, // Incremented for Quiz Results
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await db.execute('ALTER TABLE students ADD COLUMN isSetupComplete INTEGER DEFAULT 0;');
      await db.execute('ALTER TABLE selected_subjects ADD COLUMN user_id INTEGER;');
    }
    if (oldVersion < 3) {
      // Reserved for future updates 
    }
    if (oldVersion < 4) {
      await db.execute('''
        CREATE TABLE quiz_results(
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          user_id INTEGER,
          subject TEXT,
          topic TEXT,
          score REAL,
          badge TEXT,
          UNIQUE(user_id, subject, topic) ON CONFLICT REPLACE
        )
      ''');
    }
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE students(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_type TEXT,
        name TEXT,
        level TEXT,
        lang TEXT,
        isSetupComplete INTEGER DEFAULT 0
      )
    ''');

    await db.execute('''
      CREATE TABLE selected_subjects(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id INTEGER,
        subject TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE bookmarks(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id INTEGER,
        subject TEXT,
        topic TEXT,
        question TEXT,
        answer TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE quiz_results(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id INTEGER,
        subject TEXT,
        topic TEXT,
        score REAL,
        badge TEXT,
        UNIQUE(user_id, subject, topic) ON CONFLICT REPLACE
      )
    ''');
  }

  // --- Finish Setup Logic ---
  Future<void> onFinishSetup(int userId, List<String> subjects) async {
    final db = await database;
    await db.transaction((txn) async {
      // 1. Clear and Save Subjects
      await txn.delete('selected_subjects', where: 'user_id = ?', whereArgs: [userId]);
      for (var sub in subjects) {
        await txn.insert('selected_subjects', {
          'user_id': userId,
          'subject': sub
        });
      }

      // 2. CRITICAL: Force the setup complete flag to 1
      int count = await txn.update(
        'students',
        {'isSetupComplete': 1},
        where: 'id = ?',
        whereArgs: [userId],
      );

      print("Setup marked as complete for User $userId. Rows affected: $count");
    });
  }

  /// Use this in your main.dart or Splash Screen to decide which page to show.
  Future<bool> isUserSetupComplete() async {
    final student = await getStudent();
    return student != null && student['isSetupComplete'] == 1;
  }

  // --- Student Profile Methods ---
  Future<int> saveUserType(String type) async {
    final db = await database;
    return await db.insert('students', {
      'user_type': type,
      'isSetupComplete': 0,
    });
  }

  Future<void> updateStudentProfile({
    required int id,
    String? name,
    String? level,
    String? lang,
    int? isSetupComplete,
  }) async {
    final db = await database;
    Map<String, dynamic> data = {};
    if (name != null) data['name'] = name;
    if (level != null) data['level'] = level;
    if (lang != null) data['lang'] = lang;
    if (isSetupComplete != null) data['isSetupComplete'] = isSetupComplete;

    if (data.isNotEmpty) {
      await db.update('students', data, where: 'id = ?', whereArgs: [id]);
    }
  }

  Future<void> updateSetupStatus(int userId, int status) async {
    final db = await database;
    await db.update(
      'students',
      {'isSetupComplete': status},
      where: 'id = ?',
      whereArgs: [userId],
    );
  }

  Future<Map<String, dynamic>?> getStudent() async {
    final db = await database;
    final res = await db.query('students', orderBy: 'id DESC', limit: 1);
    return res.isNotEmpty ? res.first : null;
  }

  Future<void> fullReset() async {
    final db = await database;
    await db.transaction((txn) async {
      await txn.delete('students');
      await txn.delete('selected_subjects');
      await txn.delete('bookmarks');
      await txn.delete('quiz_results');
    });
  }

  // --- Selected Subjects ---
  Future<void> saveSelectedSubjects(int userId, List<String> subjects) async {
    final db = await database;
    await db.transaction((txn) async {
      await txn.delete('selected_subjects', where: 'user_id = ?', whereArgs: [userId]);
      for (var sub in subjects) {
        await txn.insert(
          'selected_subjects',
          {'user_id': userId, 'subject': sub},
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      }
    });
  }

  Future<List<String>> getSelectedSubjects(int userId) async {
    final db = await database;
    final res = await db.query('selected_subjects', where: 'user_id = ?', whereArgs: [userId]);
    return res.map((e) => e['subject'] as String).toList();
  }

  // --- Quiz Progress & Firebase Sync ---
  Future<void> saveQuizResult({
    required int userId,
    required String studentName,
    required String subject,
    required String topic,
    required double score,
    required String badge,
  }) async {
    final db = await database;

    await db.insert(
      'quiz_results',
      {
        'user_id': userId,
        'subject': subject,
        'topic': topic,
        'score': score,
        'badge': badge,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );

    _syncToFirebase(userId, studentName, subject, topic, score, badge);
  }

  Future<Map<String, int>> getBadgeCounts(int userId) async {
    final db = await database;
    final List<Map<String, dynamic>> res = await db.query(
      'quiz_results',
      columns: ['badge'],
      where: 'user_id = ?',
      whereArgs: [userId],
    );

    int gold = 0;
    int silver = 0;
    int bronze = 0;

    for (var row in res) {
      String b = row['badge'].toString().toUpperCase();
      if (b.contains('GOLD') || b.contains('රන්')) gold++;
      else if (b.contains('SILVER') || b.contains('රිදී')) silver++;
      else if (b.contains('BRONZE') || b.contains('ලෝකඩ')) bronze++;
    }

    return {'gold': gold, 'silver': silver, 'bronze': bronze};
  }

  Future<List<Map<String, dynamic>>> getResultsByTopic(int userId, String subject, String topicBase) async {
    final db = await database;
    return await db.query(
      'quiz_results',
      where: 'user_id = ? AND subject = ? AND topic LIKE ?',
      whereArgs: [userId, subject, '$topicBase%'],
    );
  }

  Future<double> getSubjectAverage(int userId, String subject) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.rawQuery('''
      SELECT AVG(score) as average 
      FROM quiz_results 
      WHERE user_id = ? AND subject = ?
    ''', [userId, subject]);

    if (maps.isNotEmpty && maps.first['average'] != null) {
      return (maps.first['average'] as num).toDouble();
    }
    return 0.0;
  }

  Future<void> _syncToFirebase(int userId, String name, String subject, String topic, double score, String badge) async {
    try {
      await FirebaseFirestore.instance
          .collection('student_progress')
          .doc('user_$userId')
          .collection('history')
          .add({
        'studentName': name,
        'subject': subject,
        'topic': topic,
        'score': score,
        'badge': badge,
        'timestamp': FieldValue.serverTimestamp(),
      });
      print("Sync Successful");
    } catch (e) {
      print("Offline: Progress saved locally. Sync will fail gracefully. $e");
    }
  }

  Future<double> getAverageScore(int userId) async {
    final db = await database;
    var res = await db.rawQuery(
      'SELECT AVG(score) as average FROM quiz_results WHERE user_id = ?',
      [userId]
    );
    return (res.first['average'] as num?)?.toDouble() ?? 0.0;
  }

  // --- Bookmarks ---
  Future<void> addBookmark(int userId, String subject, String topic, String question, String answer) async {
    final db = await database;
    await db.insert(
      'bookmarks',
      {
        'user_id': userId,
        'subject': subject,
        'topic': topic,
        'question': question,
        'answer': answer,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> removeBookmark({
    required int userId,
    required String subject,
    required String topic,
    required String question,
  }) async {
    final db = await database;
    await db.delete(
      'bookmarks',
      where: 'user_id = ? AND subject = ? AND topic = ? AND question = ?',
      whereArgs: [userId, subject, topic, question],
    );
  }

  Future<List<Map<String, dynamic>>> getBookmarks(int userId) async {
    final db = await database;
    return await db.query('bookmarks', where: 'user_id = ?', whereArgs: [userId]);
  }

  Future<bool> isBookmarked(int userId, String question) async {
    final db = await database;
    final res = await db.query(
      'bookmarks',
      where: 'user_id = ? AND question = ?',
      whereArgs: [userId, question],
    );
    return res.isNotEmpty;
  }

  Future<Map<String, dynamic>?> getQuizResult(int userId, String subject, String topic) async {
    final db = await database;
    final res = await db.query(
      'quiz_results',
      where: 'user_id = ? AND subject = ? AND topic = ?',
      whereArgs: [userId, subject, topic],
    );
    return res.isNotEmpty ? res.first : null;
  }

  Future<List<Map<String, dynamic>>> getAllResults(int userId) async {
    final db = await database;
    return await db.query('quiz_results', where: 'user_id = ?', whereArgs: [userId]);
  }
}