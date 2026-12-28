// import 'package:firebase_messaging/firebase_messaging.dart';
// import 'package:flutter/foundation.dart';
// import 'package:flutter_local_notifications/flutter_local_notifications.dart';

// class LocalNotification {
//   final notificationPlugin = FlutterLocalNotificationsPlugin();

//   static FirebaseMessaging get firebaseMessaging => FirebaseMessaging.instance;

//   bool _isInitialized = false;

//   bool get isInitialized => _isInitialized;

//   /// Create a [AndroidNotificationChannel] for heads up notifications
//   late AndroidNotificationChannel channel;

//   Future<void> initNotifications() async {
//     if (_isInitialized) return; // prevent re-intialization

//     // Android
//     const initSettingAndroid = AndroidInitializationSettings(
//       "@mipmap/ic_launcher",
//     );

//     // Ios
//     const initSettingIos = IOSInitializationSettings(
//       requestAlertPermission: true,
//       requestBadgePermission: true,
//       requestSoundPermission: true,
//     );

//     const initSetting = InitializationSettings(
//       android: initSettingAndroid,
//       iOS: initSettingIos,
//     );

//     await notificationPlugin.initialize(settings: initSetting);
//     _isInitialized = true;
//   }

//   NotificationDetails notificationDetails() {
//     return const NotificationDetails(
//       android: AndroidNotificationDetails(
//         "channelId",
//         "chanlanam",
//         channelDescription: "General notifications",
//         importance: Importance.defaultImportance,
//         priority: Priority.defaultPriority,
//         fullScreenIntent: true,
//         category: AndroidNotificationCategory.message,
//       ),
//     );
//   }

//   void showNotification({int id = 0, String? title, String? body}) async {
//     return notificationPlugin.show(
//       id: id,
//       title: title,
//       body: body,
//       notificationDetails: notificationDetails(),
//     );
//   }

//   Future<void> setupFlutterNotifications() async {
//     if (_isInitialized) {
//       return;
//     }
//     channel = const AndroidNotificationChannel(
//       'high_importance_channel', // id
//       'High Importance Notifications', // title
//       description:
//           'This channel is used for important notifications.', // description
//       importance: Importance.high,
//     );

//     /// Create an Android Notification Channel.
//     ///
//     /// We use this channel in the `AndroidManifest.xml` file to override the
//     /// default FCM channel to enable heads up notifications.
//     await notificationPlugin
//         .resolvePlatformSpecificImplementation<
//           AndroidFlutterLocalNotificationsPlugin
//         >()
//         ?.createNotificationChannel(channel);

//     /// Update the iOS foreground notification presentation options to allow
//     /// heads up notifications.
//     await FirebaseMessaging.instance
//         .setForegroundNotificationPresentationOptions(
//           alert: true,
//           badge: true,
//           sound: true,
//         );
//     _isInitialized = true;
//   }

//   void showFlutterNotification(RemoteMessage message) {
//     print('foreground message received: ${message.messageId}');
//     RemoteNotification? notification = message.notification;
//     AndroidNotification? android = message.notification?.android;
//     if (notification != null && android != null && !kIsWeb) {
//       notificationPlugin.show(
//         id: notification.hashCode,
//         title: notification.title,
//         body: notification.body,
//         notificationDetails: notificationDetails(),
//       );
//     }
//   }
// }
