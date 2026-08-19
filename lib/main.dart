import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:taskmanager/core/local/taskdb.dart';
import 'package:taskmanager/core/routes/pages.dart';
import 'package:taskmanager/core/services/connectivity_service.dart';
import 'package:taskmanager/firebase_options.dart';
import 'package:taskmanager/module/controller/task_controller.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  final dbHelper = DatabaseHelper();
  await dbHelper.initialize();

  Get.put(ConnectivityService(), permanent: true);
  Get.put(TaskController(), permanent: true);

  SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);

  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
    ),
  );

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'Task Manager',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF0D1117),
        appBarTheme: AppBarTheme(
          backgroundColor: const Color(0xFF161B22),
          elevation: 0,
          centerTitle: false,
          titleTextStyle: GoogleFonts.poppins(
            fontSize: 20,
            fontWeight: FontWeight.w600,
            color: const Color(0xFFF0F6FC),
          ),
          iconTheme: const IconThemeData(color: Color(0xFFC9D1D9)),
        ),
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFF58A6FF),
          surface: Color(0xFF161B22),
          error: Color(0xFFF85149),
        ),
        textTheme: GoogleFonts.poppinsTextTheme(ThemeData.dark().textTheme),
        splashColor: const Color(0xFF58A6FF).withOpacity(0.1),
        highlightColor: Colors.transparent,
      ),
      initialRoute: '/',
      getPages: pages,
    );
  }
}
