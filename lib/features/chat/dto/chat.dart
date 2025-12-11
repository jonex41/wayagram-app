import 'dart:io';

import 'package:json_annotation/json_annotation.dart';
import 'package:wayagram/core/controller/debug_console.dart';
import 'package:wayagram/core/utils/utils.dart';

import 'package:wayagram/features/chat/model/message.dart';
import 'package:wayagram/features/chat/state/conversation_state.dart';
import 'package:wayagram/shared/features/file/repo/waya_file_repository.dart';

part 'chat.g.dart';

@JsonSerializable()
class SendMessageDto {
  final String id;
  final MessageType type;
  final String chatId;
  final String? originalMessageId;
  final String? content;
  final String? momentId;
  final MessageModel? originalMessage;
  final List<String>? media;
  final List<String>? contacts;

  SendMessageDto({
    required this.id,
    required this.chatId,
    required this.type,
    required this.originalMessageId,
    required this.originalMessage,
    required this.content,
    required this.media,
    required this.contacts,
    required this.momentId,
  });

  factory SendMessageDto.fromJson(Map<String, dynamic> json) => _$SendMessageDtoFromJson(json);

  List<File>? get asFilesList => media?.map((file) => File(file)).toList();

  Map<String, dynamic> toBrokenJson() => _$SendMessageDtoToJson(this);

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};

    //? Also fine.
    map['media'] = media ?? [];
    map['chatId'] = chatId;
    if (originalMessageId?.isNotEmpty ?? false) map['originalMessageId'] = originalMessageId;
    if (momentId?.isNotEmpty ?? false) map['momentId'] = momentId;
    if (content?.isNotEmpty ?? false) map['content'] = content;
    map['messageType'] = type.name;
    map['senderId'] = ConversationState.self.id;
    return map;
  }

  //? This is fine.
  MessageModel buildMessage(String messageId) => MessageModel(
        id: messageId,
        isDeleted: false,
        isDeletedBySender: false,
        chatId: chatId,
        content: content,
        momentId: momentId,
        media: media
            ?.map(
              (file) => MessageMediaModel(
                id: WayaValueHelper.createUid(),
                messageId: messageId,
                mediaType: type,
                mediaUrl: file,
                createdAt: DateTime.now(),
                updatedAt: DateTime.now(),
              ),
            )
            .toList(),
        originalMessage: originalMessage,
        contacts: contacts,
        senderId: ConversationState.self.id,
        messageType: type,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
        mediaUrl: media?.firstOrNull,
        edited: false,
        originalMessageId: originalMessageId,
        forwardedFrom: null,
        isReply: originalMessageId != null,
        status: [],
        messageReaction: [],
        dto: this,
      );

  Future<SendMessageDto> uploadFiles() async {
    final files = <String>[];
    var usedType = type;
    final foundMedia = media ?? <String>[];

    //? If there is content to upload for this message...
    if (foundMedia.isNotEmpty) {
      final entity = File(foundMedia.first);
      final name = type != MessageType.voiceNote ? WayaFileHelper.generateFilename(chatId, entity) : null;
      final result = await WayaFileRepository.instance.uploadFile(entity, name);
      final extensionIndex = entity.uri.pathSegments.last.lastIndexOf(".");
      final extension = extensionIndex > -1 ? entity.uri.pathSegments.last.substring(extensionIndex + 1) : '';

      //? If this did not fail...
      if (result == null) throw "Failed to upload an image";

      //? Since this worked fine...
      files.add(result);

      //? We do not need to do all this for voice notes.
      if (type != MessageType.voiceNote) {
        final messageId = WayaValueHelper.createUid();

        //? Next, we copy the file from its source location to where it would be
        //? when we try to look for it locally.
        final target = await WayaFileHelper.getFileLocalDirectory(buildMessage(messageId), "/x/x/$name");

        //? If this does not exist...
        if (!await target.exists()) {
          try {
            await entity.copy(target.path);
            usedType = WayaFileExtensions.images.contains(extension)
                ? MessageType.image
                : WayaFileExtensions.videos.contains(extension)
                    ? MessageType.video
                    : type;
          } catch (e) {
            WayaDebugConsoleController.instance.addException(
              WayaDebugHelpers.getMessage(e),
              e,
              WayaDebugEventModule.chats,
              WayaDebugHelpers.getStackTrace(e),
            );
          }

          //? This was copied successfully.
          if (!await target.exists()) {
            WayaDebugConsoleController.instance.addException(
              "Failed to copy original file to media source destination",
              Exception("Failed to copy original file to media source destination"),
              WayaDebugEventModule.chats,
              StackTrace.current,
            );
          }
        }
      }
    }

    //? This is fine.
    return SendMessageDto(
      id: id,
      chatId: chatId,
      type: usedType,
      momentId: momentId,
      originalMessageId: originalMessageId,
      originalMessage: originalMessage,
      content: content,
      media: files,
      contacts: contacts,
    );
  }

  List<SendMessageDto> get fragmentMedia {
    //? Our list of DTOs that is our result.
    final result = <SendMessageDto>[];

    //? Now, for each media item in the message body...
    for (var i = 0; i < (media?.length ?? 0); i++) {
      final file = media![i];

      // This is fine.
      result.add(SendMessageDto(
        id: id,
        chatId: chatId,
        type: type,
        originalMessageId: i != 0 ? null : originalMessageId,
        originalMessage: i != 0 ? null : originalMessage,
        content: i != 0 ? null : content,
        momentId: i != 0 ? null : momentId,
        media: [file],
        contacts: contacts,
      ));
    }

    //? The result to return.
    return result;
  }
}
