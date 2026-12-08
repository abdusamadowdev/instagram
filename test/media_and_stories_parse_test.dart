import 'package:flutter_test/flutter_test.dart';
import 'package:team3/pages/stories/models/story_user_model.dart';
import 'package:team3/shared/api/api_config.dart';

void main() {
  test('Видеоро аз номи файл мешиносад', () {
    expect(ApiConfig.isVideo('a.mp4'), isTrue);
    expect(ApiConfig.isVideo('A.MOV'), isTrue);
    expect(ApiConfig.isVideo('a.jpg'), isFalse);
    expect(ApiConfig.isVideo(null), isFalse);
  });

  test('Суроғаҳои файл: аввал /images/, суроғаи пурра бетағйир', () {
    final list = ApiConfig.mediaCandidates('x.jpg');
    expect(list.first, '${ApiConfig.baseUrl}/images/x.jpg');
    expect(list, contains('${ApiConfig.baseUrl}/x.jpg'));
    expect(ApiConfig.mediaCandidates('http://a/b.jpg'), ['http://a/b.jpg']);
    expect(ApiConfig.mediaCandidates(''), isEmpty);
  });

  test('Stories: рӯйхати ҳамвор аз рӯи корбар гурӯҳ мешавад', () {
    final users = StoryUserModel.parseList([
      {'id': 1, 'fileName': 'a.jpg', 'userId': 'u1', 'userName': 'ali'},
      {'id': 2, 'fileName': 'b.jpg', 'userId': 'u2', 'userName': 'vali'},
      {'id': 3, 'fileName': 'c.mp4', 'userId': 'u1', 'userName': 'ali'},
    ]);
    expect(users.map((u) => u.userId), ['u1', 'u2']);
    expect(users.first.stories.length, 2);
    expect(users.first.userName, 'ali');
  });

  test('Stories: шакли {userId, stories: [...]} ҳам кор мекунад', () {
    final users = StoryUserModel.parseList({
      'data': [
        {
          'userId': 'u1',
          'userName': 'ali',
          'stories': [
            {'id': 1, 'fileName': 'a.jpg'},
          ],
        },
      ],
    });
    expect(users.single.userName, 'ali');
    expect(users.single.stories.single.fileName, 'a.jpg');
  });
}
