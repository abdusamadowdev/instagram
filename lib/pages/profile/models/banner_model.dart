/// Баннерҳое, ки зери биография ҳамчун «чип» нишон дода мешаванд
/// (Instagram: «Баннеры» → «Добавить баннеры»).
enum BannerKind {
  facebook('facebook', 'Профиль Facebook', 'facebook.com/имя'),
  whatsapp('whatsapp', 'WhatsApp', '+992 ...'),
  prompt('prompt', 'Заполните пропуски', 'Например: Мой любимый фильм — ...'),
  mentions('mentions', 'Упоминания', '@имя_пользователя'),
  hours('hours', 'Часы работы', 'Пн–Пт 9:00–18:00'),
  places('places', 'Места', 'Город, адрес');

  const BannerKind(this.id, this.title, this.hint);

  /// Калид дар [ProfileExtrasModel.banners].
  final String id;
  final String title;
  final String hint;
}
