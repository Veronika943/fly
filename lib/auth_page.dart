import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'firebase_options.dart';

// Авторизация через Firebase: Google и GitHub, плюс push-уведомления
class AuthPage extends StatelessWidget {
  const AuthPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Вход через Firebase')),
      body: Center(
        child: kIsWeb
            ? FutureBuilder(
                future: firebaseReady,
                builder: (context, snapshot) {
                  if (snapshot.hasError) {
                    return Text('Ошибка Firebase: ${snapshot.error}');
                  }
                  if (!snapshot.hasData) {
                    return const CircularProgressIndicator();
                  }
                  return const AuthView();
                },
              )
            : const Padding(
                padding: EdgeInsets.all(24),
                child: Text(
                  'Вход работает в веб-версии. Для Android приложение '
                  'нужно отдельно добавить в Firebase Console.',
                  textAlign: TextAlign.center,
                ),
              ),
      ),
    );
  }
}

class AuthView extends StatefulWidget {
  const AuthView({super.key});

  @override
  State<AuthView> createState() => _AuthViewState();
}

class _AuthViewState extends State<AuthView> {
  StreamSubscription<RemoteMessage>? _messages;

  @override
  void initState() {
    super.initState();
    // Push пришёл, когда страница открыта. Если она закрыта или свёрнута,
    // уведомление покажет service worker.
    _messages = FirebaseMessaging.onMessage.listen((message) {
      final push = message.notification;
      _show('${push?.title ?? 'Уведомление'}: ${push?.body ?? ''}');
    });
  }

  @override
  void dispose() {
    _messages?.cancel();
    super.dispose();
  }

  void _show(String text) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _signIn(AuthProvider provider) async {
    try {
      await FirebaseAuth.instance.signInWithPopup(provider);
    } on FirebaseAuthException catch (error) {
      _show('Не удалось войти: ${error.message ?? error.code}');
    }
  }

  // Получаем токен браузера и сохраняем его в базу. По этим токенам
  // GitHub Actions (Firebase DB Stats) рассылает уведомления.
  Future<void> _enablePush(User user) async {
    try {
      final messaging = FirebaseMessaging.instance;
      final settings = await messaging.requestPermission();
      if (settings.authorizationStatus != AuthorizationStatus.authorized) {
        _show('Уведомления запрещены в настройках браузера');
        return;
      }
      final token = await messaging.getToken(
        vapidKey: vapidKey,
        serviceWorkerScriptPath: 'firebase-messaging-sw.js',
      );
      if (token == null) {
        _show('Этот браузер не поддерживает push');
        return;
      }
      await FirebaseDatabase.instance.ref('fcm_tokens/${user.uid}').set({
        'token': token,
        'email': user.email,
        'updatedAt': ServerValue.timestamp,
      });
      _show('Push-уведомления включены');
    } catch (error) {
      _show('Ошибка push: $error');
    }
  }

  @override
  Widget build(BuildContext context) {
    // StreamBuilder перерисовывает экран при каждом входе и выходе
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const CircularProgressIndicator();
        }
        final user = snapshot.data;
        if (user == null) {
          return Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ElevatedButton(
                onPressed: () => _signIn(GoogleAuthProvider()),
                child: const Text('Войти через Google'),
              ),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: () => _signIn(GithubAuthProvider()),
                child: const Text('Войти через GitHub'),
              ),
            ],
          );
        }
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Вы вошли: ${user.email ?? user.displayName ?? user.uid}'),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () => _enablePush(user),
              child: const Text('Включить push-уведомления'),
            ),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: () => FirebaseAuth.instance.signOut(),
              child: const Text('Выйти'),
            ),
          ],
        );
      },
    );
  }
}
