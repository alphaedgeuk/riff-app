import 'package:firebase_core/firebase_core.dart';

class FirebaseConfig {
  static const FirebaseOptions options = FirebaseOptions(
    apiKey: "AIzaSyBBYr3EqIrXnZV-_pMJUUPZOJk-Oa4h7_c",
    authDomain: "ae-base.firebaseapp.com",
    projectId: "ae-base",
    storageBucket: "ae-base.firebasestorage.app",
    messagingSenderId: "190258876091",
    appId: "1:190258876091:web:6ae1dfc3c409062ee4e39e",
    measurementId: "G-2DR0MFSH9N",
  );

  static const String defaultPhotoURL =
      'https://firebasestorage.googleapis.com/v0/b/ae-base.firebasestorage.app/o/default_profile.png?alt=media&token=5b3c514a-281d-420f-8ae7-ec98a539b8b8';

  static const String appURL = 'https://ae-base.web.app';
}
