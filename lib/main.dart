import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:skillhub/pages/splash_screen.dart';
import 'firebase_options.dart';

//this is my latest version
//this is my latest version

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Firebase first2
  await Firebase.initializeApp(
    //options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(const MyApp());
}


class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.teal,
          brightness: Brightness.dark,
        ),
      ),
      debugShowCheckedModeBanner: false,
      title: 'SkillHub',
      // theme: ThemeData(
      //   colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      //   useMaterial3: true,
      // ),
      home: const SplashScreen(),
    );
  }
}




// colors  for our app:
// orange: #ff7648
//white
// purple: #8f98ff
//pink type : #fe8183
//blue type : #5e83ec
//another pink: #ec5e78
//green: #4dc590
//another blue: #65a5db


//Color(0xffF2F0EF), //off white