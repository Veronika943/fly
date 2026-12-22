import 'package:firebase_core/firebase_core.dart';

// Настройки веб-приложения из Firebase Console. Это открытые данные,
// они такие же, как на сайте veronika943.github.io.
const firebaseOptions = FirebaseOptions(
  apiKey: 'AIzaSyDY_wYz0hyuokr99iqmANseqBMq8KbzhKw',
  authDomain: 'flutter-dbadb.firebaseapp.com',
  databaseURL: 'https://flutter-dbadb-default-rtdb.firebaseio.com',
  projectId: 'flutter-dbadb',
  storageBucket: 'flutter-dbadb.firebasestorage.app',
  messagingSenderId: '420611874275',
  appId: '1:420611874275:web:82835d8dc8af8f8756d4d6',
  measurementId: 'G-ZMBLH48E1N',
);

// Открытый ключ для push-уведомлений в браузере
const vapidKey =
    'BLXSNldR_a0rE5WagI10P3ErxHM_x_78_HG9Y_DYA8eBzNkXmFGAG35YJ3V9mHI3V5TSF3pMtpRfUa7B697Z-l8';

// Подключение к Firebase. Выполнится один раз, при первом обращении.
final firebaseReady = Firebase.initializeApp(options: firebaseOptions);
