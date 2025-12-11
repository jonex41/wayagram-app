import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:socket_io_client/socket_io_client.dart' as socket_io;
import 'package:wayagram/config/environment.dart';
import 'package:wayagram/core/data/secure_data_source.dart';
import 'package:wayagram/core/utils/utils.dart';
import 'package:wayagram/features/chat/model/message.dart';
import 'package:wayagram/features/chat/state/conversation_state.dart';
import 'package:wayagram/features/chat/vm/chat.dart';
import 'package:wayagram/features/chat/vm/conversation_vm.dart';

class WayaChatSocketArgs {
  static int _lastId = -1;
  final int id;
  final String chatId;
  final String eventUid;
  final String command;
  final int timestamp;
  final String senderId;
  final String? messageId;
  final String? content;
  final String? action;
  final bool? isSynced;
  final bool? isFlag;

  //? This is fine.
  WayaChatSocketArgs._({
    required this.id,
    required this.command,
    required this.eventUid,
    required this.chatId,
    required this.senderId,
    required this.timestamp,
    this.action,
    this.content,
    this.messageId,
    this.isSynced,
    this.isFlag,
  });

  factory WayaChatSocketArgs.typing(String chatId, bool isTyping,
      [bool? isSynced, bool? isFlagged]) {
    return WayaChatSocketArgs._(
      id: _lastId++,
      eventUid: WayaValueHelper.createUid(),
      timestamp: DateTime.now().millisecondsSinceEpoch,
      command: "typing",
      chatId: chatId,
      senderId: ConversationState.self.id,
      action: isTyping ? 'start-typing' : 'stop-typing',
      isSynced: isSynced,
      isFlag: isFlagged,
    );
  }

  factory WayaChatSocketArgs.sendMessage(String chatId, String messageId,
      [bool? isSynced, bool? isFlagged]) {
    return WayaChatSocketArgs._(
      id: _lastId++,
      eventUid: WayaValueHelper.createUid(),
      timestamp: DateTime.now().millisecondsSinceEpoch,
      command: "sendMessage",
      chatId: chatId,
      senderId: ConversationState.self.id,
      messageId: messageId,
      isSynced: isSynced,
      isFlag: isFlagged,
    );
  }

  factory WayaChatSocketArgs.markAsRead(String chatId, String messageId,
      [bool? isSynced, bool? isFlagged]) {
    return WayaChatSocketArgs._(
      id: _lastId++,
      eventUid: WayaValueHelper.createUid(),
      timestamp: DateTime.now().millisecondsSinceEpoch,
      command: "markAsRead",
      chatId: chatId,
      senderId: ConversationState.self.id,
      messageId: messageId,
      isSynced: isSynced,
      isFlag: isFlagged,
    );
  }

  factory WayaChatSocketArgs.markAllAsRead(String chatId,
      [bool? isSynced, bool? isFlagged]) {
    return WayaChatSocketArgs._(
      id: _lastId++,
      eventUid: WayaValueHelper.createUid(),
      timestamp: DateTime.now().millisecondsSinceEpoch,
      command: "markAllAsRead",
      chatId: chatId,
      senderId: ConversationState.self.id,
      isSynced: isSynced,
      isFlag: isFlagged,
    );
  }

  factory WayaChatSocketArgs.deleteMessage(String chatId, String messageId,
      [bool? isSynced, bool? isFlagged]) {
    return WayaChatSocketArgs._(
      id: _lastId++,
      eventUid: WayaValueHelper.createUid(),
      timestamp: DateTime.now().millisecondsSinceEpoch,
      command: "deleteMessage",
      chatId: chatId,
      senderId: ConversationState.self.id,
      messageId: messageId,
      isSynced: isSynced,
      isFlag: isFlagged,
    );
  }

  factory WayaChatSocketArgs.join(String chatId,
      [bool? isSynced, bool? isFlagged]) {
    return WayaChatSocketArgs._(
      id: _lastId++,
      eventUid: WayaValueHelper.createUid(),
      timestamp: DateTime.now().millisecondsSinceEpoch,
      command: "join",
      action: "join",
      chatId: chatId,
      senderId: ConversationState.self.id,
      isSynced: isSynced,
      isFlag: isFlagged,
    );
  }

  factory WayaChatSocketArgs.special(
    String command,
    String chatId, {
    String? action,
    String? messageId,
    bool? isSynced,
    bool? isFlagged,
  }) {
    return WayaChatSocketArgs._(
      id: _lastId++,
      eventUid: WayaValueHelper.createUid(),
      timestamp: DateTime.now().millisecondsSinceEpoch,
      command: command,
      chatId: chatId,
      senderId: ConversationState.self.id,
      action: action,
      messageId: messageId,
      isSynced: isSynced,
      isFlag: isFlagged,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'chatId': chatId,
      'eventUid': eventUid,
      'senderId': senderId,
      'timestamp': timestamp,
      if (messageId != null) 'messageId': messageId,
      if (content != null) 'content': content,
      if (action != null) 'action': action,
      if (isSynced != null) 'isSynced': isSynced,
      if (isFlag != null) 'isFlag': isFlag,
    };
  }

  factory WayaChatSocketArgs.fromJson(Map<String, dynamic> json) {
    return WayaChatSocketArgs._(
      command: "",
      eventUid: json['eventUid'],
      timestamp: json['timestamp'],
      id: json['id'],
      chatId: json['chatId'],
      senderId: json['senderId'],
      messageId: json['messageId'],
      content: json['content'],
      action: json['action'],
      isSynced: json['isSynced'],
      isFlag: json['isFlag'],
    );
  }
}

class WayaSocketController {
  static final instance = WayaSocketController._();
  static final history = <WayaChatSocketArgs>[];

  // Now the fields.
  final _rooms = <String>[];
  final _retryDuration = const Duration(milliseconds: 500);
  final secureDataSource = WayaSecureDataSource();
  WidgetRef? ref;
  Timer? _timer;
  socket_io.Socket? _socket;

  WayaChatSocketArgs _quickDecode(dynamic data) {
    return WayaChatSocketArgs.fromJson(data);
  }

  // This is fine.
  WayaSocketController._();

  /// Safe method to execute code that uses ref, handling disposed widget state
  Future<T?> safeRefExecution<T>(Future<T> Function() action) async {
    try {
      if (ref == null) return null;
      return await action();
    } catch (e) {
      if (e
          .toString()
          .contains('Cannot use "ref" after the widget was disposed')) {
        debugPrint('Ignoring socket event - widget was disposed');
        return null;
      }
      rethrow;
    }
  }

  /// Our utility function used to connect to the chat socket for this client.
  Future<void> connect(WidgetRef ref) async {
    if (_socket != null) {
      return;
    }

    //? This is fine too.
    this.ref = ref;

    //? This should only be update when necessary.
    _socket = socket_io.io(
      AppEnvironment.apiBaseUrl,
      socket_io.OptionBuilder()
          .setPath("/communication-service/socket.io/")
          .setTransports(['websocket', 'polling']) // Our transport options.
          .disableAutoConnect() // disable auto-connection
          .setReconnectionDelay(_retryDuration.inMilliseconds)
          .setReconnectionDelayMax(_retryDuration.inMilliseconds)
          .setTimeout(30000) // 30 second timeout
          .enableForceNew() // Force new connection to prevent profiling issues
          .setQuery({
            'token': await secureDataSource.getToken(),
          })
          .setExtraHeaders({
            'Authorization': 'Bearer ${await secureDataSource.getToken()}',
          })
          .build(),
    );

    //? When we connect to this one...
    _socket!.onConnect(
      (data) {
        debugPrint("socket-log> Connected to socket");
      },
    );

    //? When something goes wrong.
    _socket!.onError((event) {
      debugPrint("socket-error> Socket error: $event");
    });

    //? Handle disconnection
    _socket!.onDisconnect((data) {
      debugPrint("socket-log> Socket disconnected: $data");
    });

    //? Handle connection timeout
    _socket!.on('connect_timeout', (data) {
      debugPrint("socket-error> Connection timeout: $data");
    });

    //? Handle connection error
    _socket!.on('connect_error', (data) {
      debugPrint("socket-error> Connection error: $data");
    });

    //? Set up the ordinals for the events originating from this user.
    WayaChatSocketArgs._lastId = ConversationState.self.id.hashCode;

    //? Connect our socket.
    _socket = _socket!.connect();
  }

  /// Our utility function to disconnect the network controller.
  Future<void> disconnect() async {
    if (_socket == null) return;

    debugPrint("socket-log> Socket disconnecting...");

    // Cancel the retry timer first
    _timer?.cancel();
    _timer = null;

    // Clear all listeners to prevent memory leaks
    try {
      _socket!.clearListeners();
    } catch (e) {
      debugPrint("socket-error> Error clearing listeners: $e");
    }

    // Disconnect and dispose
    try {
      _socket!.disconnect();
      _socket!.dispose();
    } catch (e) {
      debugPrint("socket-error> Error during disconnect: $e");
    }

    _socket = null;
    ref = null; // Clear the ref to prevent further usage
    _rooms.clear();

    debugPrint("socket-log> Socket disconnected successfully");
  }

  /// Our utility that is required ot help us ensure that our socket is always
  /// connected to the internet.
  Future<void> ensureConnected(WidgetRef ref) async {
    //? Update the reference.
    this.ref = ref;

    //? This is
    _timer ??= Timer.periodic(
      _retryDuration,
      (_) async {
        try {
          //? This is fine.
          if (_socket?.connected == true) return;

          //? If this is not connected, try to reconnect
          debugPrint("socket-log> Attempting to reconnect...");
          await connect(ref);
          await listen(ref);
        } catch (e) {
          debugPrint("socket-error> Reconnection failed: $e");
          // On error, clean up and try again next cycle
          if (_socket != null) {
            try {
              _socket!.disconnect();
              _socket!.dispose();
            } catch (disconnectError) {
              debugPrint(
                  "socket-error> Error during cleanup: $disconnectError");
            }
            _socket = null;
          }
        }
      },
    );
  }

  /// Our utility function used to update the contents of each chat list inside
  /// of a users conversations geed.
  Future<void> updateChats() async {
    await safeRefExecution(() async {
      final notifier = ref!.read(conversationProvider.notifier);

      //? Wait for this to finish
      await debounce(key: "chat-list-update", () async {
        await notifier.getChats(true);
        await notifier.getArchivedChats(true);
      })();
    });
  }

  /// Our utility function that is used to start listening for socket events.
  Future<void> listen(WidgetRef ref) async {
    final socket = _socket!;

    //? This is fine.
    this.ref = ref;

    //? If this has been done.
    if (socket.hasListeners("messageRead")) {
      return;
    }

    //? When you connect, notify the user that you have connected.
    socket.onConnect(
      (data) {
        //? If you connect, notify the peers to pull the chat.
        _timer?.cancel();
        _timer = null;
      },
    );

    //? When you disconnect, notify the controller to start trying to reconnect.
    //? This should keep trying until it succeeds.
    socket.onDisconnect((data) => ensureConnected(ref));

    //? On any event.
    socket.onAny(
      (event, args) {
        debugPrint("socket(${ConversationState.self.id})-$event> <--#$args");
      },
    );

    //? First, listen for the request to fetch chat lists again.
    socket.on(
      "chatListUpdate",
      (data) async {
        await safeRefExecution(() async {
          await updateChats();
        });
      },
    );

    //? Second, listen for the request to mark a certain chat as read.
    socket.on(
      "messageRead",
      (data) async {
        await safeRefExecution(() async {
          final args = _quickDecode(data);
          final chatNotifier = ref.read(chatProvider(args.chatId).notifier);

          //? Since we are in this chat...
          await chatNotifier.getMessages(true);

          //? Wait for this to finish
          await updateChats();
        });
      },
    );

    //? Third, listen for when the other user starts typing.
    socket.on(
      "start-typing",
      (data) async {
        await safeRefExecution(() async {
          final args = _quickDecode(data);
          final chatNotifier = ref.read(chatProvider(args.chatId).notifier);

          //? If this is not fine.
          if (args.senderId == ConversationState.self.id) return;

          // This is fine.
          chatNotifier.startTyping(args.senderId);
        });
      },
    );

    //? Fourth, listen for when the other user stops typing.
    socket.on(
      "stop-typing",
      (data) async {
        await safeRefExecution(() async {
          final args = _quickDecode(data);
          final chatNotifier = ref.read(chatProvider(args.chatId).notifier);

          //? If this is not fine.
          if (args.senderId == ConversationState.self.id) return;

          // This is fine.
          chatNotifier.stopTyping(args.senderId);
        });
      },
    );

    //? Fifth, listen for when a message has been deleted from the conversation.
    socket.on(
      "messageDeleted",
      (data) async {
        await safeRefExecution(() async {
          final args = _quickDecode(data);
          final chatNotifier = ref.read(chatProvider(args.chatId).notifier);

          //? If this is not fine.
          if (args.messageId == null) return;

          // This is fine.
          chatNotifier.removeMessage(args.messageId!);

          //? Wait for this to finish
          await updateChats();
        });
      },
    );

    //? Sixth, listen for when a message has been received by me.
    socket.on(
      "recieveMessage",
      (data) async {
        await safeRefExecution(() async {
          final args = _quickDecode(data);
          final chatNotifier = ref.read(chatProvider(args.chatId).notifier);

          //? If this is not fine.
          if (args.messageId == null) return;

          // This is fine.
          await chatNotifier.getMessage(args.messageId!);
          await chatNotifier.updateMessageStatus(
            chatNotifier.isActive
                ? MessageStatusCode.read
                : MessageStatusCode.delivered,
            args.messageId!,
          );

          //? Wait for this to finish
          await updateChats();
        });
      },
    );

    //? Seventh, listen for when all messages should be read by me.
    socket.on(
      "readMessages",
      (data) async {
        await safeRefExecution(() async {
          final args = _quickDecode(data);
          //? Ban this user from triggering infinite refreshes.
          if (args.senderId == ConversationState.self.id) return;

          // This is fine.
          await updateChats();
        });
      },
    );

    //? Finally, listen for when a new conversation is started.
    socket.on(
      "join",
      (data) async {
        await safeRefExecution(() async {
          await updateChats();
        });
      },
    );
  }

  /// Our utility used to emit a given notification to the chat stream.
  Future<void> emit(WayaChatSocketArgs args) async {
    if (_socket == null) return;
    _socket!.emit(args.command, args.toJson());
    history.add(args);
    debugPrint("socket-${args.command}> -->\$${args.toJson()}");
  }

  /// Our utility function used to emit a join instruction so we can enter all
  /// the rooms we need to enter.
  Future<void> join(String room) async {
    if (_rooms.contains(room)) return;
    emit(WayaChatSocketArgs.join(room));
    _rooms.add(room);
  }
}
