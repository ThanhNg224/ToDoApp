import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../core/notifications/firebase_api.dart';
import '../core/notifications/notification_service.dart';
import '../features/tasks/data/firestore_task_repository.dart';
import '../firebase_options.dart';
import 'todo_app.dart';

// Handles incoming FCM messages when the app is completely terminated.
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  // You must call initializeApp again here if the app is not already running.
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  // Actually show the notification to the user
  if (message.notification != null) {
    NotificationService.showNotification(
      title: message.notification!.title ?? 'New Message',
      body: message.notification!.body ?? '',
    );
  }
}

Future<void> bootstrap() async {
  WidgetsFlutterBinding.ensureInitialized();

  // 1. Initialize Firebase
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  // 2. Register background handler BEFORE any other Firebase Messaging operations
  FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

  // 3. Initialize notification services
  await NotificationService.instance.requestPermission();
  await NotificationService.instance.setupFlutterNotifications();
  NotificationService.instance.handleBackgroundMessages();

  // 4. Initialize Firebase API (move this after background handler registration)
  await FirebaseApi().initNotifications();

  // 5. Run the app
  runApp(
    TodoApp(repository: FirestoreTaskRepository(FirebaseFirestore.instance)),
  );
}
