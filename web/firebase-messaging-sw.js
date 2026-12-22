// Service worker: принимает push, когда страница закрыта или свёрнута
importScripts('https://www.gstatic.com/firebasejs/10.12.0/firebase-app-compat.js');
importScripts('https://www.gstatic.com/firebasejs/10.12.0/firebase-messaging-compat.js');

firebase.initializeApp({
  apiKey: 'AIzaSyDY_wYz0hyuokr99iqmANseqBMq8KbzhKw',
  authDomain: 'flutter-dbadb.firebaseapp.com',
  projectId: 'flutter-dbadb',
  storageBucket: 'flutter-dbadb.firebasestorage.app',
  messagingSenderId: '420611874275',
  appId: '1:420611874275:web:82835d8dc8af8f8756d4d6'
});

// Уведомление с заголовком и текстом Firebase покажет сам
firebase.messaging();
