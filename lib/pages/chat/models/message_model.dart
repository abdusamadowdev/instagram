import 'package:team3/shared/helpers/json_reader.dart';

class MessageModel {
  MessageModel({
    required this.id,
    required this.userId,
    required this.text,
    required this.file,
    required this.sentAt,
  });

  final int id;
  final String userId;
  final String text;
  final String file;
  final DateTime? sentAt;

  factory MessageModel.fromJson(Map<String, dynamic> json) => MessageModel(
    id: JsonReader.integer(json, const ['messageId', 'id']),
    userId: JsonReader.string(json, const ['userId', 'sendUserId']),
    text: JsonReader.string(json, const ['messageText', 'text']),
    file: JsonReader.string(json, const ['file', 'fileName']),
    sentAt: JsonReader.date(json, const [
      'sendMassageDate',
      'sendMessageDate',
      'createdAt',
    ]),
  );
}
