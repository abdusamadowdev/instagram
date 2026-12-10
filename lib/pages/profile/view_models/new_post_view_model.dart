import 'package:team3/pages/profile/models/follow_user_model.dart';
import 'package:team3/pages/profile/models/location_model.dart';
import 'package:team3/pages/profile/models/picked_media_model.dart';
import 'package:team3/pages/profile/services/new_post_service.dart';
import 'package:team3/pages/profile/services/profile_service.dart';
import 'package:team3/pages/profile/services/profile_storage.dart';
import 'package:team3/shared/mvvm/base_view_model.dart';
import 'package:team3/shared/token/token_storage.dart';

/// Экрани охирин: подпись, отметки, место, «Ваша история», черновик, «Поделиться».
class NewPostViewModel extends BaseViewModel {
  NewPostViewModel({
    required this.mode,
    required this.media,
    NewPostService? service,
    ProfileService? profileService,
    ProfileStorage? storage,
  }) : _service = service ?? NewPostService(),
       _profile = profileService ?? ProfileService(),
       _storage = storage ?? ProfileStorage();

  final CreateMode mode;
  final List<PickedMediaModel> media;
  final NewPostService _service;
  final ProfileService _profile;
  final ProfileStorage _storage;

  LocationModel? location;
  List<LocationModel> locations = [];
  bool locationsLoading = false;

  /// «Отметить людей».
  List<FollowUserModel> people = [];
  final List<FollowUserModel> tagged = [];
  bool peopleLoading = false;

  /// «Поделиться также в... Ваша история» — танҳо агар расм бошад.
  bool alsoStory = false;

  bool get isReel => mode == CreateMode.reel;

  bool get canAlsoStory => media.any((m) => !m.isVideo);

  bool get canShare => media.isNotEmpty && !isLoading;

  void setAlsoStory(bool value) {
    alsoStory = value;
    update();
  }

  void setLocation(LocationModel? value) {
    location = value;
    update();
  }

  Future<void> searchLocations(String city) async {
    locationsLoading = true;
    update();
    try {
      locations = await _service.getLocations(
        city: city.trim().isEmpty ? null : city.trim(),
      );
    } catch (_) {
      locations = [];
    }
    locationsLoading = false;
    update();
  }

  /// Ҷои навро месозад ва интихоб мекунад (ҳамаи 4 майдон ҳатмӣ).
  Future<bool> addLocation(String city) async {
    final c = city.trim();
    final model = LocationModel(
      id: 0,
      city: c,
      state: c,
      zipCode: '0',
      country: c,
    );
    final ok = await run(() => _service.addLocation(model));
    if (ok) setLocation(model);
    return ok;
  }

  Future<void> loadPeople() async {
    if (people.isNotEmpty) return;
    peopleLoading = true;
    update();
    try {
      final id = TokenStorage.userId;
      final all = [
        ...await _profile.getSubscriptions(id),
        ...await _profile.getSubscribers(id),
      ];
      final byId = <String, FollowUserModel>{};
      for (final u in all) {
        if (u.userId.isNotEmpty) byId.putIfAbsent(u.userId, () => u);
      }
      people = byId.values.toList();
    } catch (_) {
      people = [];
    }
    peopleLoading = false;
    update();
  }

  bool isTagged(FollowUserModel u) => tagged.any((t) => t.userId == u.userId);

  void toggleTag(FollowUserModel u) {
    isTagged(u)
        ? tagged.removeWhere((t) => t.userId == u.userId)
        : tagged.add(u);
    update();
  }

  /// Подпись + @отметки (сервер майдони алоҳида надорад).
  String _content(String caption) {
    final tags = tagged.map((u) => '@${u.userName}').join(' ');
    return [caption.trim(), tags].where((s) => s.isNotEmpty).join('\n');
  }

  /// `add-post` майдони location надорад — номи ҷой ба `Title` меравад.
  Future<bool> share(String caption) => run(() async {
    final files = [for (final m in media) await m.toApiFile('Images')];
    await _service.addPost(
      images: files,
      title: location?.label,
      content: _content(caption),
    );
    if (alsoStory && canAlsoStory) {
      final image = media.firstWhere((m) => !m.isVideo);
      await _service.addStory(await image.toApiFile('Image'));
    }
  });

  Future<void> saveDraft(String caption) => _storage.addDraft(
    PostDraftModel(
      mode: mode,
      media: media,
      caption: caption,
      createdAt: DateTime.now(),
    ),
  );

  /// Режими «История»: танҳо расм ба `AddStories`.
  Future<bool> shareStory() => run(() async {
    for (final m in media.where((m) => !m.isVideo)) {
      await _service.addStory(await m.toApiFile('Image'));
    }
  });
}
