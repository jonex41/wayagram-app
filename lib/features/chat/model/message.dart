import 'package:json_annotation/json_annotation.dart';
import 'package:wayagram/features/chat/dto/chat.dart';
import 'package:wayagram/features/chat/state/conversation_state.dart';

part 'message.g.dart';

// This is fine.
enum MessageType {
  text._("text"),
  voiceNote._("voiceNote"),
  sticker._("sticker"),
  image._("image"),
  video._("video"),
  file._("file"),
  location._("location"),
  contact._("contact"),
  call._("call"),

  @JsonValue("missed_call")
  missedCall._("missed_call");

  final String value;
  const MessageType._(this.value);
}

// The status of messages.
enum MessageStatusCode { sent, deleted, read, delivered }

// The kind of deletion you want to perform on this message.
enum MessageDeleteAction {
  @JsonValue('delete-for-me')
  deleteForMe('delete-for-me'),

  @JsonValue('delete-for-everyone')
  deleteForEveryone('delete-for-everyone');

  const MessageDeleteAction(this.value);
  final String value;
}

@JsonSerializable()
class MessageMediaModel {
  final String id;
  final String messageId;
  final MessageType mediaType;
  final String mediaUrl;
  final DateTime createdAt;
  final DateTime updatedAt;

  const MessageMediaModel({
    required this.id,
    required this.messageId,
    required this.mediaType,
    required this.mediaUrl,
    required this.createdAt,
    required this.updatedAt,
  });

  factory MessageMediaModel.fromJson(Map<String, dynamic> json) =>
      _$MessageMediaModelFromJson(json);

  Map<String, dynamic> toJson() => _$MessageMediaModelToJson(this);
}

@JsonSerializable()
class MessageReactionModel {
  final String id;
  final String messageId;
  final String userId;
  final String reaction;

  // Construct.
  const MessageReactionModel({
    required this.id,
    required this.messageId,
    required this.userId,
    required this.reaction,
  });

  factory MessageReactionModel.fromJson(Map<String, dynamic> json) =>
      _$MessageReactionModelFromJson(json);

  Map<String, dynamic> toJson() => _$MessageReactionModelToJson(this);
}

@JsonSerializable()
class MessageStatusModel {
  final String id;
  final String messageId;
  final String userId;
  final MessageStatusCode status;
  final DateTime createdAt;

  // Construct.
  MessageStatusModel({
    required this.id,
    required this.messageId,
    required this.userId,
    required this.status,
    required this.createdAt,
  });

  factory MessageStatusModel.fromJson(Map<String, dynamic> json) =>
      _$MessageStatusModelFromJson(json);

  Map<String, dynamic> toJson() => _$MessageStatusModelToJson(this);
}

@JsonSerializable()
class MessageModel {
  final String id;
  final String chatId;
  final String senderId;
  final String? content;
  final String? mediaUrl;
  final MessageType messageType;
  final bool edited;
  final String? originalMessageId;
  final MessageModel? originalMessage;
  final String? forwardedFrom;
  final bool isReply;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String? momentId;
  final List<MessageStatusModel>? status;
  final List<MessageMediaModel>? media;
  final List<MessageReactionModel>? messageReaction;
  final bool? isDeletedBySender;
  final bool? isDeleted;

  // Front-end implementations.
  final List<String>? contacts;
  final bool? isError;
  final SendMessageDto? dto;

  // This is fine.
  MessageModel({
    required this.id,
    required this.chatId,
    required this.senderId,
    required this.content,
    required this.mediaUrl,
    required this.messageType,
    required this.edited,
    required this.originalMessageId,
    required this.originalMessage,
    required this.forwardedFrom,
    required this.isReply,
    required this.createdAt,
    required this.updatedAt,
    required this.status,
    required this.media,
    required this.messageReaction,
    required this.contacts,
    required this.isDeleted,
    required this.isDeletedBySender,
    required this.momentId,
    this.isError,
    this.dto,
  });

  String get contentDescription {
    return switch (messageType) {
      MessageType.file =>
       // media?.length == 1 ? 'Shared a file' : '${media?.length ?? 1} files',
        media?.length == 1 ? 'Shared a file' : '${media?.length ?? 1} file',
      MessageType.location => "Shared location",
      MessageType.voiceNote => "Shared a voicenote",
      MessageType.video => "Shared a video",
      MessageType.image => "Shared an image",
      MessageType.contact => "Shared a contact",
      MessageType.text => content ?? "",
      MessageType.sticker => "Shared a sticker",
      MessageType.call => "Started a call",
      MessageType.missedCall => "Started a call",
    };
  }

  MessageStatusModel? get otherStatus {
    return status
        ?.where((receipt) => receipt.userId != ConversationState.self.id)
        .firstOrNull;
  }

  MessageStatusModel? get myStatus {
    return status
        ?.where((receipt) => receipt.userId == ConversationState.self.id)
        .firstOrNull;
  }

  DateTime? get readAt {
    return otherStatus?.status == MessageStatusCode.read
        ? otherStatus?.createdAt
        : null;
  }

  DateTime? get deliveredAt {
    return otherStatus?.status == MessageStatusCode.delivered
        ? otherStatus?.createdAt
        : null;
  }

  Map<String, int> get reactionPairs {
    final result = <String, int>{};

    //? Now we iterate on each pair.
    for (final reaction in messageReaction ?? <MessageReactionModel>[]) {
      final count = result[reaction.reaction] ?? 0;
      result[reaction.reaction] = count + 1;
    }

    //? This is fine.
    return result;
  }

  // This is fine.
  factory MessageModel.fromJson(Map<String, dynamic> json) =>
      _$MessageModelFromJson(json);

  // This is fine.
  Map<String, dynamic> toJson() => _$MessageModelToJson(this);

  /// Clones this message in an attempt to set whether this is an error or not.
  MessageModel copyWith(bool isError, MessageModel? replyTo) {
    return MessageModel(
      id: id,
      chatId: chatId,
      senderId: senderId,
      content: content,
      mediaUrl: mediaUrl,
      messageType: messageType,
      edited: edited,
      dto: isError ? dto : null,
      originalMessageId: replyTo?.id ?? originalMessageId,
      originalMessage: replyTo ?? originalMessage,
      momentId: momentId,
      forwardedFrom: forwardedFrom,
      isReply: isReply,
      createdAt: createdAt,
      updatedAt: updatedAt,
      status: status,
      media: media,
      messageReaction: messageReaction,
      contacts: contacts,
      isError: isError,
      isDeleted: isDeleted,
      isDeletedBySender: isDeletedBySender,
    );
  }
}
