import 'package:firebase_auth/firebase_auth.dart'; 
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_application_1/firebase_options.dart';
import 'package:flutter_application_1/type_Selection.dart'; 
import 'package:flutter_application_1/Teacher/teacher_Dashboard.dart'; 
import 'package:flutter_application_1/Student/database_helper.dart'; 
import 'package:flutter_application_1/Student/OL/dashboard_ol.dart'; 
import 'package:flutter_application_1/Student/AL/dashboard_al.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Edu Come',
      theme: ThemeData(
        primarySwatch: Colors.indigo,
        useMaterial3: true,
      ),
      debugShowCheckedModeBanner: false,
      routes: {
        '/userType': (context) => const UserTypePage(),
      },
      home: StreamBuilder<User?>(
        stream: FirebaseAuth.instance.authStateChanges(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Scaffold(body: Center(child: CircularProgressIndicator()));
          }

          // TEACHER LOGIC (Firebase)
          if (snapshot.hasData && snapshot.data != null) {
            return TeacherPortalRoot(
              initialIndex: 0, 
              teacherId: snapshot.data!.uid,
            );
          }

          // STUDENT LOGIC (SQLite)
          return FutureBuilder<Map<String, dynamic>?>(
            future: DBHelper().getStudent(), 
            builder: (context, studentSnapshot) {
              if (studentSnapshot.connectionState == ConnectionState.waiting) {
                return const Scaffold(body: Center(child: CircularProgressIndicator()));
              }

              final student = studentSnapshot.data;

              // Check if student exists and setup is finished
              if (student != null && student['isSetupComplete'] == 1) {
                final String level = student['level'] ?? 'O/L'; // Default to O/L if null
                final String name = student['name'] ?? "Student";
                final String lang = student['lang'] ?? "English";
                final int id = student['id'];

                
                // 2. LEVEL-BASED ROUTING
                if (level == 'A/L') {
                  return DashboardALPage(
                    studentName: name,
                    lang: lang,
                    userId: id,
                    selectedSubjects: const [], name: '', // Dashboard will load these via initState
                  );
                } else {
                  return DashboardOLPage(
                    studentName: name,
                    lang: lang,
                    userId: id,
                    selectedSubjects: const [],
                    name: name,
                  );
                }
              }

              return const UserTypePage();
            },
          );
        },
      ),
    );
  }
}