import 'package:team3/pages/profile/models/banner_model.dart';
import 'package:team3/shared/helpers/json_reader.dart';

/// Маълумоти профил, ки сервер барояш endpoint надорад ва дар телефон нигоҳ дошта мешавад:
/// ном, username, местоимения, ссылки, категория, тамос, метки ИИ, тартиби grid.
class ProfileExtrasModel {
  const ProfileExtrasModel({
    this.name = '',
    this.userName = '',
    this.pronouns = '',
    this.links = const [],
    this.category = '',
    this.phone = '',
    this.email = '',
    this.aiLabel = false,
    this.showCategory = true,
    this.showContact = true,
    this.gridOrder = const [],
    this.banners = const {},
  });

  final String name;
  final String userName;
  final String pronouns;
  final List<String> links;
  final String category;
  final String phone;
  final String email;
  final bool aiLabel;
  final bool showCategory;
  final bool showContact;

  /// id-ҳои постҳо бо тартиби дилхоҳ («Изменить порядок публикаций в сетке»).
  final List<int> gridOrder;

  /// Баннерҳо: [BannerKind.id] → матн (масалан `whatsapp` → рақам).
  final Map<String, String> banners;

  String banner(BannerKind kind) => banners[kind.id] ?? '';

  /// Баннерҳои пуркардашуда бо тартиби [BannerKind].
  List<BannerKind> get activeBanners => [
    for (final k in BannerKind.values)
      if (banner(k).isNotEmpty) k,
  ];

  /// Баннерро илова/иваз мекунад; матни холӣ — баннерро нест мекунад.
  ProfileExtrasModel withBanner(BannerKind kind, String value) {
    final map = Map<String, String>.of(banners);
    final v = value.trim();
    if (v.isEmpty) {
      map.remove(kind.id);
    } else {
      map[kind.id] = v;
    }
    return copyWith(banners: map);
  }

  bool get hasContact => phone.isNotEmpty || email.isNotEmpty;

  /// Чанд «баннер» дар профил ҳаст (контакт + ссылкаҳо + баннерҳо).
  int get bannerCount =>
      (hasContact ? 1 : 0) + links.length + activeBanners.length;

  ProfileExtrasModel copyWith({
    String? name,
    String? userName,
    String? pronouns,
    List<String>? links,
    String? category,
    String? phone,
    String? email,
    bool? aiLabel,
    bool? showCategory,
    bool? showContact,
    List<int>? gridOrder,
    Map<String, String>? banners,
  }) => ProfileExtrasModel(
    name: name ?? this.name,
    userName: userName ?? this.userName,
    pronouns: pronouns ?? this.pronouns,
    links: links ?? this.links,
    category: category ?? this.category,
    phone: phone ?? this.phone,
    email: email ?? this.email,
    aiLabel: aiLabel ?? this.aiLabel,
    showCategory: showCategory ?? this.showCategory,
    showContact: showContact ?? this.showContact,
    gridOrder: gridOrder ?? this.gridOrder,
    banners: banners ?? this.banners,
  );

  factory ProfileExtrasModel.fromJson(Map<String, dynamic> json) =>
      ProfileExtrasModel(
        name: JsonReader.string(json, const ['name']),
        userName: JsonReader.string(json, const ['userName']),
        pronouns: JsonReader.string(json, const ['pronouns']),
        links: JsonReader.strings(json, const ['links']),
        category: JsonReader.string(json, const ['category']),
        phone: JsonReader.string(json, const ['phone']),
        email: JsonReader.string(json, const ['email']),
        aiLabel: JsonReader.boolean(json, const ['aiLabel']),
        showCategory: json['showCategory'] != false,
        showContact: json['showContact'] != false,
        gridOrder: [
          for (final v in (json['gridOrder'] as List? ?? const []))
            if (v is int) v,
        ],
        banners: {
          for (final e in ((json['banners'] as Map?) ?? const {}).entries)
            if (e.value is String) '${e.key}': e.value as String,
        },
      );

  Map<String, dynamic> toJson() => {
    'name': name,
    'userName': userName,
    'pronouns': pronouns,
    'links': links,
    'category': category,
    'phone': phone,
    'email': email,
    'aiLabel': aiLabel,
    'showCategory': showCategory,
    'showContact': showContact,
    'gridOrder': gridOrder,
    'banners': banners,
  };
}
