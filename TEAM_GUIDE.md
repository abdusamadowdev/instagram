# Instagram — Group 3 · Дастури даста

Лоиҳаи амалӣ: Instagram дар Flutter, бо MVVM.
Swagger (ягона сервери дуруст): **http://31.222.229.253:8003/swagger/index.html**
`store-api.softclub.tj` API-и **дигар** аст (мағоза). Онро истифода набаред.

---

## 1. Кӣ чӣ кор мекунад

| Нафар | Папкаҳо (`lib/pages/`) | Экранҳо |
|---|---|---|
| **Nozanin** (Team lead) | `home_page`, `stories` | Лента, пост + шарҳҳо, сатри stories, тамошои story |
| **Sino** | `login_register`, `chat` | Login, Register, Forgot password, рӯйхати чатҳо, чат |
| **Abubakr** | `explore`, `reels` | Grid-и Explore, ҷустуҷӯ + таърихи ҷустуҷӯ, Reels |
| **Rajabali** | `profile`, `settings` | Профил, follow, Saved, пости нав, Edit profile, парол, Logout |

Ҳар кас **танҳо дар папкаҳои худ** менависад.
`lib/shared/`, `lib/navigation/`, `lib/main.dart` ва `pubspec.yaml` ба **Team lead** тааллуқ доранд.
Агар дар он ҷо чизе лозим шавад, ба Team lead гӯед.

> Дар код номи одамон ҳеҷ ҷо навишта намешавад. Соҳиби папка танҳо дар ҳамин ҷадвал аст.

---

## 2. Сохтори папкаҳо

```
lib/
├── main.dart                     ← оғоз (Team lead)
├── navigation/
│   ├── app_routes.dart           ← ҳамаи route-ҳо. Ягона пули байни саҳифаҳо
│   └── main_shell.dart           ← менюи поён: Home · Explore · Reels · Profile
├── shared/                       ← умумӣ. Ҳама истифода мебаранд, танҳо Team lead иваз мекунад
│   ├── api/        api_client, api_config, api_exception, api_file
│   ├── token/      token_storage (JWT, userId)
│   ├── mvvm/       base_view_model, view_model_builder
│   ├── design/     app_colors, app_sizes, app_text_styles, app_theme
│   ├── helpers/    json_reader, time_ago, validators
│   └── widgets/    avatar_view, network_image_view, state_view, loading/error/empty_view
└── pages/
    └── <саҳифа>/
        ├── models/        ← *_model.dart       маълумот + fromJson/toJson
        ├── services/      ← *_service.dart     ТАНҲО ин ҷо ба API муроҷиат мекунад
        ├── view_models/   ← *_view_model.dart  мантиқ ва ҳолат (loading, error, рӯйхатҳо)
        ├── views/         ← *_view.dart        экран, танҳо UI
        └── widgets/       ← қисмҳои хурди UI-и ҳамин саҳифа (PostCard, ChatBubble ...)
```

Номи файлҳо: `post_model.dart`, `home_service.dart`, `home_view_model.dart`, `home_view.dart`.
Калимаи `Screen` / `Page` истифода намешавад.

---

## 3. MVVM: кӣ чиро медонад

```
View  ──даъват──▶  ViewModel  ──даъват──▶  Service  ──▶  ApiClient  ──▶  сервер
  ▲                    │
  └──── update() ──────┘   (ViewModelBuilder экранро аз нав мекашад)
```

- **View** Service-ро намебинад. Танҳо `vm.posts`, `vm.isLoading`, `vm.error` -ро мехонад ва `vm.load()`, `vm.toggleLike()` -ро даъват мекунад.
- **ViewModel** аз `BaseViewModel` мерос мегирад. Ҳар амали серверро дар `run(() async { ... })` мепечонад, ва loading/error худ ба худ кор мекунанд.
- **Service** ҳар endpoint-ро як метод месозад ва Model бармегардонад.
- **Model** JSON-ро ба класс табдил медиҳад (`JsonReader` хатоҳои `null`-ро намегузорад).

Намунаи пурра: `lib/pages/home_page/` (`post_model` → `home_service` → `home_view_model` → `home_view`).

---

## 4. Қоидаҳо (`flutter test` онҳоро худкор месанҷад)

1. **Саҳифа саҳифаи дигарро import намекунад.** Ҷоиз аст фақат: папкаи худ, `shared/`, `navigation/app_routes.dart`.
2. **Ба саҳифаи дигар рафтан** танҳо бо route: `Navigator.pushNamed(context, AppRoutes.postDetails, arguments: post.id)`.
3. **Ранг танҳо аз `AppColors`.** `Colors.red`, `Color(0xFF...)` дар `pages/` манъ аст.
4. **`package:http` танҳо дар `ApiClient`.** Саҳифаҳо бевосита ба сервер намераванд.
5. Ҳар саҳифа ҳамаи 5 папкаро дорад (`models, services, view_models, views, widgets`).
6. Агар як endpoint ба ду саҳифа лозим бошад (масалан `like-post`), **ҳар кас дар Service-и худ** метод менависад. Ин такрор қасдан аст, то ҳеҷ кас ба дигаре вобаста набошад.
7. Модели саҳифаи дигарро истифода набаред. Ҳар саҳифа модели худро дорад (`PostModel` дар Home, `ReelModel` дар Reels).

Пеш аз ҳар push: `flutter analyze` ва `flutter test`. Ҳарду бояд тоза бошанд.

---

## 5. Тақсимоти API (кӣ кадом endpoint-ро истифода мебарад)

Ҳамаи ин методҳо **аллакай** дар `services/` навишта шудаанд. Кори шумо: онҳоро дар Swagger санҷед, Model-ро дуруст кунед ва UI созед.

### Nozanin: `home_page` + `stories`
| Метод | Endpoint | Ҷой |
|---|---|---|
| GET | `/Post/get-following-post?UserId&PageNumber&PageSize` | `home_service` |
| POST | `/Post/like-post?postId` | `home_service`, `post_details_service` |
| POST | `/Post/add-post-favorite` JSON `{postId}` | `home_service`, `post_details_service` |
| POST | `/Post/view-post?postId` | `home_service` |
| GET | `/Post/get-post-by-id?id` | `post_details_service` |
| POST | `/Post/add-comment` JSON `{comment, postId}` | `post_details_service` |
| DELETE | `/Post/delete-comment?commentId` | `post_details_service` |
| DELETE | `/Post/delete-post?id` | `post_details_service` |
| GET | `/Story/get-stories` | `story_service` |
| GET | `/Story/get-user-stories/{userId}` | `story_service` |
| GET | `/Story/get-my-stories` | `story_service` |
| GET | `/Story/GetStoryById?id` | `story_service` |
| POST | `/Story/LikeStory?storyId` | `story_service` |
| POST | `/Story/add-story-view?StoryId` | `story_service` |
| POST | `/Story/AddStories?PostId` form-data `Image` | `story_service` |
| DELETE | `/Story/DeleteStory?id` | `story_service` |

### Sino: `login_register` + `chat`
| Метод | Endpoint | Ҷой |
|---|---|---|
| POST | `/Account/login` JSON `{userName, password}` | `auth_service` |
| POST | `/Account/register` JSON `{userName, fullName, email, password, confirmPassword}` | `auth_service` |
| DELETE | `/Account/ForgotPassword?Email` | `auth_service` |
| DELETE | `/Account/ResetPassword?Token&Email&Password&ConfirmPassword` | `auth_service` |
| GET | `/Chat/get-chats` | `chat_service` |
| GET | `/Chat/get-chat-by-id?chatId` | `chat_service` |
| POST | `/Chat/create-chat?receiverUserId` | `chat_service` |
| PUT | `/Chat/send-message` form-data `ChatId, MessageText, File` | `chat_service` |
| DELETE | `/Chat/delete-message?massageId` | `chat_service` |
| DELETE | `/Chat/delete-chat?chatId` | `chat_service` |
| GET | `/User/get-users?UserName` (барои чати нав) | `chat_service` |

### Abubakr: `explore` + `reels`
| Метод | Endpoint | Ҷой |
|---|---|---|
| GET | `/Post/get-posts?PageNumber&PageSize` | `explore_service` |
| GET | `/User/get-users?UserName` | `explore_service` |
| POST / GET / DELETE / DELETE | `/User/add-search-history?Text`, `get-search-histories`, `delete-search-history?id`, `delete-search-histories` | `explore_service` |
| POST / GET / DELETE / DELETE | `/User/add-user-search-history?UserSearchId`, `get-user-search-histories`, `delete-user-search-history?id`, `delete-user-search-histories` | `explore_service` |
| GET | `/Post/get-reels?PageNumber&PageSize` | `reels_service` |
| POST | `/Post/like-post`, `/Post/view-post`, `/Post/add-comment`, `/Post/add-post-favorite` | `reels_service` |

### Rajabali: `profile` + `settings`
| Метод | Endpoint | Ҷой |
|---|---|---|
| GET | `/UserProfile/get-my-profile` | `profile_service` |
| GET | `/UserProfile/get-user-profile-by-id?id` | `profile_service` |
| GET | `/UserProfile/get-is-follow-user-profile-by-id?followingUserId` | `profile_service` |
| GET | `/UserProfile/get-post-favorites?PageNumber&PageSize` | `profile_service` |
| GET | `/Post/get-my-posts`, `/Post/get-posts?UserId` | `profile_service` |
| POST | `/FollowingRelationShip/add-following-relation-ship?followingUserId` | `profile_service` |
| DELETE | `/FollowingRelationShip/delete-following-relation-ship?followingUserId` | `profile_service` |
| GET | `/FollowingRelationShip/get-subscribers?UserId`, `get-subscriptions?UserId` | `profile_service` |
| POST | `/Post/add-post` form-data `Title, Content, Images[]` | `new_post_service` |
| GET / POST | `/Location/get-Locations`, `/Location/add-Location` | `new_post_service` |
| PUT | `/UserProfile/update-user-profile` JSON `{about, gender}` | `settings_service` |
| PUT | `/UserProfile/update-user-image-profile` form-data `imageFile` | `settings_service` |
| DELETE | `/UserProfile/delete-user-image-profile` | `settings_service` |
| PUT | `/Account/ChangePassword?OldPassword&Password&ConfirmPassword` | `settings_service` |
| DELETE | `/User/delete-user?userId` | `settings_service` |

Истифода намешаванд (лозим нестанд): `Location/get-Location-by-id`, `update-Location`, `delete-Location`.

---

## 6. Swagger: нозукиҳо ва хатоҳои маъмул

### Чӣ тавр дар Swagger санҷидан
1. `POST /Account/login` → **Try it out** → `{"userName": "...", "password": "..."}` → Execute.
2. Аз ҷавоб `data`-ро (token) нусха гиред.
3. Тугмаи **Authorize** (қулф) → нависед: `Bearer <token>` (калимаи `Bearer`, фосила, token).
4. Акнун ҳар endpoint-ро санҷед. Ҷавобро бо `fromJson`-и Model-и худ муқоиса кунед.

### Шакли ҷавоб
Ҳамеша: `{ "data": ..., "errors": [ ... ], "statusCode": 200 }`.
`ApiClient` худаш `data`-ро бармегардонад ва агар `errors` холӣ набошад, `ApiException` мепартояд.
Хато дар экран: `vm.error`.

### Кодҳои хато
| Код | Маъно | Чӣ кор кунем |
|---|---|---|
| **401** | Token нест ё кӯҳна шуд | Аз нав login кунед. Дар Swagger: Authorize-ро фаромӯш кардед |
| **400** | Маълумоти нодуруст | `errors`-ро хонед. Масалан, `"Your username or password is incorrect!!!"` |
| **404** | Endpoint ё id нодуруст | Ҳарфҳои калон/хурдро санҷед (поёнро бинед) |
| **415** | Content-Type нодуруст | JSON ба ҷои form-data фиристодед ё баръакс |
| **500** | Хатои сервер | Скриншоти Swagger + body-ро ба Team lead фиристед |

### Ҷойҳое, ки бештар хато мекунанд (айнан мисли Swagger нависед!)
- **`massageId`** дар `/Chat/delete-message`. Дар сервер ҳамин хел хато навишта шудааст. `messageId` кор намекунад.
- **Ҳарфҳои калон дар роҳ:** `get-Locations`, `add-Location`, `LikeStory`, `GetStoryById`, `AddStories`, `DeleteStory`, `ForgotPassword`, `ChangePassword`.
- **Ҳарфҳои калон дар query:** `UserId`, `PageNumber`, `StoryId`, `Text`, `UserSearchId`, `Email`. Вале `postId`, `chatId`, `id`, `followingUserId` бо ҳарфи хурд.
- `/Story/get-user-stories/{userId}`: userId **дар роҳ** аст, на дар query.
- `ForgotPassword` ва `ResetPassword` **DELETE** ҳастанд, `ChangePassword` **PUT** бо query (на JSON).
- `send-message` **PUT** ва **form-data** аст (на JSON).
- **Номи майдонҳои файл** гуногунанд: `Images` (add-post), `Image` (AddStories), `File` (send-message), `imageFile` (расми профил).
- `add-post` бе ақаллан 1 расм кор намекунад (`Images` ҳатмӣ).
- `gender`: `0` ё `1` (enum `Gender` дар `settings/models`).
- Бе token ҳамаи endpoint-ҳо (ба ҷуз login/register) **401** медиҳанд.

### Санҷиши рӯзи 1 (ҳар кас барои endpoint-ҳои худ)
- Шакли ҷавобро бо Model-и худ муқоиса кунед. Калидҳои `fromJson` тахминӣ навишта шудаанд, онҳоро дуруст кунед.
- Рӯйхатҳо: `data` массив аст ё `{ data: [...], totalPage... }` (paged)? `JsonReader.list` ҳардуро мефаҳмад.
- **Расмҳо:** суроға `http://31.222.229.253:8003/images/<fileName>` кор мекунад? Агар не, ба Team lead гӯед, то `ApiConfig.imageUrl` иваз шавад.
- `TokenStorage.userId`: token-ро дар jwt.io кушоед ва бинед, ки id дар кадом калид аст (`sid`, `nameid`, ...).

---

## 7. Дизайн: як палитра барои ҳама

**Дизайн DARK аст**, мисли Instagram-и ҳозира. Менюи поён: Home · Reels · Messages · Search · Profile; «+» (пости нав) дар чапи AppBar-и Home.

Ҳама аз `lib/shared/design/` мегиранд. Рақам ва рангро «аз худ» нанависед.

| Ранг | Код | Кай |
|---|---|---|
| `AppColors.background` | `#0C1014` | заминаи экран |
| `AppColors.surface` | `#1C2127` | майдони TextField |
| `AppColors.inputFill` | `#25292E` | ҷойи холии расм, search |
| `AppColors.divider` | `#2B3036` | хатҳо, ҳошия |
| `AppColors.textPrimary` | `#F5F5F5` | матни асосӣ |
| `AppColors.textSecondary` | `#A8A8A8` | вақт, тавсиф, hint |
| `AppColors.primary` | `#4A5DF9` | тугмаҳои кабуд (Log in, Create, Share) |
| `AppColors.accent` | `#708DFF` | матни кабуд (Requests, Follow) |
| `AppColors.like` | `#FF3040` | дил ❤ |
| `AppColors.error` | `#ED4956` | хатоҳо, Log out |
| `AppColors.bubbleMine` / `bubbleOther` | `#4A5DF9` / `#25292E` | паёмҳои чат |
| `AppColors.dark` / `onDark` | `#000000` / `#FFFFFF` | Stories, Reels |
| `AppColors.storyGradient` | зард → норинҷӣ → гулобӣ → бунафш → кабуд | ҳалқаи story |

- **Фосила:** `AppSizes.xs 4 · s 8 · m 12 · l 16 · xl 24 · xxl 32`
- **Радиус:** `AppSizes.radius` (8), `radiusBubble` (22)
- **Avatar:** `avatarSmall` 32 (шарҳ) · `avatarMedium` 44 (пост, чат) · `avatarStory` 64 · `avatarProfile` 86
- **Матн:** `AppTextStyles.username`, `body`, `secondary`, `caption`, `title`, `count`, `logo`. Тағйир лозим бошад, `copyWith`.
- **Widget-ҳои тайёр:** `AvatarView(image:, hasStory:)`, `NetworkImageView(image:)`, `StateView(...)` (loading/хато/холӣ).
- Тугма ва TextField-ро ранг накунед. `AppTheme` онҳоро худаш мисли Instagram месозад.
- **Иконаҳо: танҳо `AppIcons.*`** (`lib/shared/design/app_icons.dart`). Онҳо иконаҳои борик мисли Instagram ҳастанд: `AppIcons.like / liked`, `comment`, `share`, `save / saved`, `more`, `messenger`, `close`, `back`, `delete`. Иконаи нав лозим шуд, ба Team lead гӯед. `Icons.*`-и Flutter ғафс аст ва дигар хел менамояд.
- **Логотип:** `Text('Instagram', style: AppTextStyles.logo)` (шрифти GrandHotel).
- **Вақт:** `timeAgo(date)` → «5m», «3h», «2d» (stories, chat, шарҳ); `timeAgoLong(date)` → «2 days ago» (зери пост).
- **Рақамҳо:** `formatCount(1284)` → «1,284»; `formatCount(15300, compact: true)` → «15.3K».
- **Видео/расм:** `MediaView(file: ...)` худаш мефаҳмад, ки видео аст ё расм.

---

## 8. Нақшаи 7 рӯз

Ҳар рӯз охир: `flutter analyze` + `flutter test`, баъд push ба branch-и худ.

| Рӯз | Nozanin (Home + Stories) | Sino (Login + Chat) | Abubakr (Explore + Reels) | Rajabali (Profile + Settings) |
|---|---|---|---|---|
| **1** | Лоиҳаро ба ҳама медиҳад. Ҳамаи endpoint-ҳои худро дар Swagger месанҷад, Model-ҳоро дуруст мекунад. Суроғаи расмҳоро месанҷад | Login/Register дар Swagger, ҳисоби санҷишӣ барои даста месозад. Model-ҳои chat | Endpoint-ҳои Explore/Reels ва 8 endpoint-и таърих дар Swagger. Model-ҳо | Endpoint-ҳои Profile/Follow/Settings дар Swagger. Model-ҳо |
| **2** | `widgets/post_card.dart`: avatar, расм, ❤, 💬, 🔖, матн, вақт | Дизайни Login ва Register мисли Instagram | Grid-и Explore (3 сутун), кушодани пост | Сарлавҳаи профил: avatar, 3 рақам, bio, тугмаҳо |
| **3** | Like/Saved дар лента, pull-to-refresh, саҳифабандӣ (loadMore) | Forgot/Reset password, хатоҳо дар форма | Ҷустуҷӯи корбар + таърихи ҷустуҷӯ (нишон/нест кардан) | Grid-и постҳо + таби Saved, Follow/Unfollow |
| **4** | Post details: шарҳҳо, илова/нест кардани шарҳ, нест кардани пости худ | Рӯйхати чатҳо + чати нав (ҷустуҷӯи корбар → create-chat) | Reels: PageView + `video_player` дар `widgets/` | Пости нав: интихоби расмҳо, preview, Share |
| **5** | Сатри stories + «Your story» (илова бо `image_picker`) | Экрани чат: паёмҳо, фиристодан, нест кардан | Reels: like, шарҳ (bottom sheet), view | Followers/Following рӯйхат, профили корбари дигар |
| **6** | Story viewer: таймер, progress bar, like, view | Фиристодани расм дар чат, навсозии худкор | Explore/Reels: loadMore, ҳолатҳои холӣ ва хато | Settings: Edit profile (about, gender, расм), Change password, Logout |
| **7** | **Ҳама якҷоя:** merge ба `main`, санҷиши пурра (login → лента → story → explore → reels → profile → chat → logout), ислоҳи хатоҳо, як дизайн дар ҳама ҷо | ← | ← | ← |

Агар кор барвақт тамом шуд, ба дигарон кумак кунед, вале **дар папкаи онҳо не**. Маслиҳат диҳед, ё соҳиби папка худ навиштан гирад.

---

## 9. Git

```
main            ← танҳо Team lead merge мекунад
├── home-stories        (Nozanin)
├── login-chat          (Sino)
├── explore-reels       (Abubakr)
└── profile-settings    (Rajabali)
```

- Ҳар субҳ: `git pull origin main` → `git merge main` ба branch-и худ.
- Commit-ҳои хурд ва фаҳмо: `home: add PostCard like button`.
- `pubspec.yaml`, `shared/`, `navigation/` -ро худатон иваз накунед. Ба Team lead нависед, ӯ иваз мекунад.
- Пакетҳои лозимӣ аллакай ҳастанд: `http`, `shared_preferences`, `image_picker`, `video_player`.

---

## 10. Оғоз

```bash
flutter pub get
flutter run            # Android emulator ё телефон
flutter analyze        # бояд "No issues found"
flutter test           # қоидаҳои 4-ро месанҷад
```

- **Windows:** агар хатои `symlink support` барояд, **Developer Mode**-ро фаъол кунед (`start ms-settings:developers`).
- **Android:** `INTERNET` ва `usesCleartextTraffic` (сервер `http` аст) аллакай дар `AndroidManifest.xml` ҳастанд.
- **Chrome (web):** сервер метавонад бо CORS манъ кунад. Беҳтар дар Android санҷед.
