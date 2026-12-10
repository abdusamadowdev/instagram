import 'package:flutter_test/flutter_test.dart';
import 'package:team3/pages/chat/models/message_model.dart';

MessageModel _msg(String text, {String file = ''}) => MessageModel(
  id: 1,
  userId: 'u1',
  userName: 'ali',
  userImage: '',
  text: text,
  file: file,
  sentAt: null,
);

void main() {
  test('паёми овозӣ шинохта мешавад ва матни пинҳон нишон дода намешавад', () {
    final m = _msg(MessageModel.encodeVoice(7), file: 'a1b2c3');
    expect(m.isVoice, isTrue);
    expect(m.voiceSeconds, 7);
    expect(m.isImage, isFalse);
    expect(m.body, isEmpty);
    expect(m.preview(mine: true), 'Шумо: Паёми овозӣ 🎤');
  });

  test('бе файл — овоз нест; сурат мисли пештара', () {
    expect(_msg(MessageModel.encodeVoice(3)).isVoice, isFalse);
    final photo = _msg('', file: 'photo.jpg');
    expect(photo.isVoice, isFalse);
    expect(photo.isImage, isTrue);
  });
}
