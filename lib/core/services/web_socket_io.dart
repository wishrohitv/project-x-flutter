import 'package:flutter/foundation.dart';
// ignore: library_prefixes
import 'package:socket_io_client/socket_io_client.dart' as IO;

import '../constants/config.dart';
import '../data/local_provider/local_storage_provider.dart';

class WebSocketIo {
  late final IO.Socket socket;

  WebSocketIo() {
    debugPrint("Running sockets.............");
    // LocalNotification().initNotifications();
    socket = IO.io(Config.BaseApiStringOrigin, <String, dynamic>{
      'transports': ['websocket'],
      'autoConnect': true,
      'auth': <String, dynamic>{'id': 2, 'name': 'dart client'},
    });

    socket.onConnect((_) {
      debugPrint('Connecting to socket server');
      socket.emit("auth_connect", {
        "access_token": LocalStorageProvider.getAccessToken,
      });
    });

    socket.on("on_connect", (data) {
      debugPrint(data.toString());
    });

    socket.on('on_message', (data) {
      debugPrint('on_message: ${data.toString()}');
      final rdata = Map<String, String>.from(data);
      // LocalNotification().showNotification(
      //   id: 4,
      //   title: "memer.in",
      //   body: rdata["message"],
      // );
    });

    socket.onError((data) {
      debugPrint(data.toString());
    });
    socket.on("on_broadcast", (data) {
      debugPrint("Broadcast: $data");
    });

    socket.onDisconnect((_) => debugPrint('Socket disconnected'));

    socket.on('fromServer', (data) {
      debugPrint('fromServer: ${data.toString()}');
    });
  }
}
