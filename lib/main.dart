import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import 'auth_page.dart';
import 'posts_page.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Fly',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      ),
      // Задание 2: каждому экрану даём имя, по нему открываем через pushNamed
      initialRoute: '/',
      routes: {
        '/': (context) => const HomePage(),
        '/second': (context) => const SecondPage(),
        '/auth': (context) => const AuthPage(),
        '/posts': (context) => const PostsPage(),
      },
    );
  }
}

// ---------- Задание 0: локальное уведомление ----------

final notifications = FlutterLocalNotificationsPlugin();

// Подготовка библиотеки. Нужна один раз, до первого уведомления.
Future<void> initNotifications() async {
  await notifications.initialize(
    settings: const InitializationSettings(
      android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      iOS: DarwinInitializationSettings(),
    ),
  );
}

// Спрашивает у пользователя разрешение. В браузере и на Android это
// делают разные части библиотеки.
Future<bool> askPermission() async {
  if (kIsWeb) {
    final web = notifications
        .resolvePlatformSpecificImplementation<
          WebFlutterLocalNotificationsPlugin
        >();
    return await web?.requestNotificationsPermission() ?? false;
  }
  final android = notifications
      .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin
      >();
  return await android?.requestNotificationsPermission() ?? true;
}

Future<void> showNotification() async {
  await notifications.show(
    id: 0,
    title: 'Привет!',
    body: 'Это локальное уведомление',
    notificationDetails: const NotificationDetails(
      android: AndroidNotificationDetails(
        'main_channel',
        'Уведомления приложения',
        importance: Importance.high,
        priority: Priority.high,
      ),
    ),
  );
}

// ---------- Задание 1: функция для FutureBuilder ----------

// Фейковая работа: ждём три секунды и возвращаем строку.
Future<String> loadText() async {
  await Future.delayed(const Duration(seconds: 3));
  return 'Данные загружены!';
}

// ---------- Экраны ----------

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  // Future храним в переменной. Если вызвать loadText() прямо в build,
  // загрузка будет начинаться заново при каждой перерисовке.
  late Future<String> _text;

  @override
  void initState() {
    super.initState();
    _text = loadText();
  }

  Future<void> _notify() async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      await initNotifications();
      if (await askPermission()) {
        await showNotification();
      } else {
        messenger.showSnackBar(
          const SnackBar(content: Text('Уведомления запрещены в настройках')),
        );
      }
    } catch (error) {
      messenger.showSnackBar(SnackBar(content: Text('Ошибка: $error')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Главный экран')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SizedBox(
              height: 60,
              child: Center(
                child: FutureBuilder<String>(
                  future: _text,
                  // snapshot - текущее состояние Future: ещё ждём,
                  // пришла ошибка или пришли данные
                  builder: (context, snapshot) {
                    if (snapshot.connectionState != ConnectionState.done) {
                      return const CircularProgressIndicator();
                    }
                    if (snapshot.hasError) {
                      return Text('Ошибка: ${snapshot.error}');
                    }
                    return Text(snapshot.data ?? 'Нет данных');
                  },
                ),
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () {
                setState(() {
                  _text = loadText();
                });
              },
              child: const Text('Загрузить ещё раз'),
            ),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: _notify,
              child: const Text('Показать уведомление'),
            ),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: () {
                Navigator.pushNamed(
                  context,
                  '/second',
                  arguments: 'Привет с главного экрана!',
                );
              },
              child: const Text('Открыть второй экран'),
            ),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: () => Navigator.pushNamed(context, '/auth'),
              child: const Text('Вход через Firebase'),
            ),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: () => Navigator.pushNamed(context, '/posts'),
              child: const Text('GetX и HTTP'),
            ),
          ],
        ),
      ),
    );
  }
}

class SecondPage extends StatelessWidget {
  const SecondPage({super.key});

  @override
  Widget build(BuildContext context) {
    // Достаём то, что передали в pushNamed через arguments
    final message = ModalRoute.of(context)?.settings.arguments as String?;

    return Scaffold(
      appBar: AppBar(title: const Text('Второй экран')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(message ?? 'Сообщения нет'),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Назад'),
            ),
          ],
        ),
      ),
    );
  }
}
