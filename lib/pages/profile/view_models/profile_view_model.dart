import 'package:team3/pages/profile/models/highlight_model.dart';
import 'package:team3/pages/profile/models/profile_extras_model.dart';
import 'package:team3/pages/profile/models/profile_model.dart';
import 'package:team3/pages/profile/models/profile_post_model.dart';
import 'package:team3/pages/profile/services/profile_service.dart';
import 'package:team3/pages/profile/services/profile_storage.dart';
import 'package:team3/shared/api/api_file.dart';
import 'package:team3/shared/mvvm/base_view_model.dart';
import 'package:team3/shared/storage/my_note_storage.dart';
import 'package:team3/shared/storage/repost_storage.dart';
import 'package:team3/shared/token/token_storage.dart';

/// Табҳои зери header: публикации · reels · репосты · отметки.
enum ProfileTab { posts, reels, reposts, tagged }

class ProfileViewModel extends BaseViewModel {
  /// `userId == null` — профили худам.
  ProfileViewModel(
    this.userId, {
    ProfileService? service,
    ProfileStorage? storage,
  }) : _service = service ?? ProfileService(),
       _storage = storage ?? ProfileStorage();

  final String? userId;
  final ProfileService _service;
  final ProfileStorage _storage;

  ProfileModel? profile;
  List<ProfilePostModel> posts = [];
  bool isFollowing = false;
  ProfileTab tab = ProfileTab.posts;
  bool aboutExpanded = false;

  /// Танҳо барои профили худам (дар телефон).
  ProfileExtrasModel extras = const ProfileExtrasModel();
  List<HighlightModel> highlights = [];
  List<PromotionModel> promotions = [];

  /// Пас аз ивази расм зиёд мешавад — URL-и нав, cache-и кӯҳна истифода намешавад.
  int _imageVersion = 0;

  String get avatar {
    final image = profile?.image ?? '';
    if (image.isEmpty || _imageVersion == 0) return image;
    return '$image${image.contains('?') ? '&' : '?'}v=$_imageVersion';
  }

  void imageChanged() => _imageVersion = DateTime.now().millisecondsSinceEpoch;

  bool get isMine => userId == null || userId == TokenStorage.userId;

  String get displayName => isMine && extras.name.isNotEmpty
      ? extras.name
      : (profile?.fullName ?? '');

  String get displayUserName => isMine && extras.userName.isNotEmpty
      ? extras.userName
      : (profile?.userName ?? '');

  /// Постҳо бо тартиби «Изменить порядок публикаций в сетке».
  List<ProfilePostModel> get orderedPosts {
    final order = extras.gridOrder;
    if (!isMine || order.isEmpty) return posts;
    final byId = {for (final p in posts) p.id: p};
    return [
      for (final id in order)
        if (byId.containsKey(id)) byId[id]!,
      ...posts.where((p) => !order.contains(p.id)),
    ];
  }

  List<ProfilePostModel> get reels =>
      orderedPosts.where((p) => p.isVideo).toList();

  List<ProfilePostModel> get visiblePosts => switch (tab) {
    ProfileTab.posts => orderedPosts,
    ProfileTab.reels => reels,
    ProfileTab.reposts => reposts,
    ProfileTab.tagged => const [],
  };

  /// Repost-ҳои ман (аз 🔁 дар Reels). Сервер endpoint надорад —
  /// дар дастгоҳ нигоҳ дошта мешаванд, бинобар ин танҳо дар профили худам.
  List<ProfilePostModel> reposts = [];

  Future<void> loadReposts() async {
    if (!isMine) return;
    reposts = [
      for (final e in await RepostStorage.all())
        ProfilePostModel(id: e.postId, files: e.files),
    ];
    update();
  }

  /// Сервер баъзан postCount-ро намефиристад — он гоҳ аз рӯйхат мегирем.
  int get postCount {
    final count = profile?.postCount ?? 0;
    return count > 0 ? count : posts.length;
  }

  Future<void> load() => run(() async {
    // Дархостҳо якҷоя (параллел) — сервер ба ҳар дархост ~2 сония ҷавоб медиҳад.
    if (isMine) {
      final results = await Future.wait<Object?>([
        _service.getMyProfile(),
        _service.getMyPosts(),
        loadLocal(),
      ]);
      profile = results[0] as ProfileModel;
      posts = results[1] as List<ProfilePostModel>;
    } else {
      final id = userId!;
      final results = await Future.wait<Object?>([
        _service.getProfile(id),
        _service.getUserPosts(id),
        _service.isFollowing(id),
      ]);
      profile = results[0] as ProfileModel;
      posts = results[1] as List<ProfilePostModel>;
      isFollowing = results[2] as bool;
    }
  });

  /// Маълумоти дар телефон буда (бе сервер).
  Future<void> loadLocal() async {
    if (!isMine) return;
    extras = await _storage.extras();
    highlights = await _storage.highlights();
    promotions = await _storage.promotions();
    await loadReposts();
    // Заметкаи ман (ҳамон заметкаи Чат).
    await MyNoteStorage.refresh();
    update();
  }

  void selectTab(ProfileTab value) {
    tab = value;
    update();
    // Repost дар Reels шуда бошад, ҳангоми кушодани таб нав мекунем.
    if (value == ProfileTab.reposts) loadReposts();
  }

  void expandAbout() {
    aboutExpanded = true;
    update();
  }

  Future<bool> toggleFollow() async {
    final p = profile;
    if (p == null || isMine) return false;
    final ok = await run(
      () =>
          isFollowing ? _service.unfollow(p.userId) : _service.follow(p.userId),
    );
    if (ok) {
      isFollowing = !isFollowing;
      p.subscribersCount += isFollowing ? 1 : -1;
      update();
    }
    return ok;
  }

  /// «Instants» — расм аз камера фавран ба story.
  Future<bool> addStory(ApiFile image) => run(() => _service.addStory(image));

  Future<void> deleteHighlight(HighlightModel h) async {
    highlights = highlights.where((x) => x.id != h.id).toList();
    await _storage.saveHighlights(highlights);
    update();
  }
}
