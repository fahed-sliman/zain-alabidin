/// Arabic names of the 114 surahs, indexed 0..113.
///
/// Used to fill in surahs the `/recitations/surahs/progress` endpoint does not
/// return, and to translate API-provided English names (e.g. `Al-Fātiḥah`)
/// before display (D7).
class SurahNames {
  SurahNames._();

  static const List<String> arabic = [
    'الفاتحة',
    'البقرة',
    'آل عمران',
    'النساء',
    'المائدة',
    'الأنعام',
    'الأعراف',
    'الأنفال',
    'التوبة',
    'يونس',
    'هود',
    'يوسف',
    'الرعد',
    'إبراهيم',
    'الحجر',
    'النحل',
    'الإسراء',
    'الكهف',
    'مريم',
    'طه',
    'الأنبياء',
    'الحج',
    'المؤمنون',
    'النور',
    'الفرقان',
    'الشعراء',
    'النمل',
    'القصص',
    'العنكبوت',
    'الروم',
    'لقمان',
    'السجدة',
    'الأحزاب',
    'سبأ',
    'فاطر',
    'يس',
    'الصافات',
    'ص',
    'الزمر',
    'غافر',
    'فصلت',
    'الشورى',
    'الزخرف',
    'الدخان',
    'الجاثية',
    'الأحقاف',
    'محمد',
    'الفتح',
    'الحجرات',
    'ق',
    'الذاريات',
    'الطور',
    'النجم',
    'القمر',
    'الرحمن',
    'الواقعة',
    'الحديد',
    'المجادلة',
    'الحشر',
    'الممتحنة',
    'الصف',
    'الجمعة',
    'المنافقون',
    'التغابن',
    'الطلاق',
    'التحريم',
    'الملك',
    'القلم',
    'الحاقة',
    'المعارج',
    'نوح',
    'الجن',
    'المزمل',
    'المدثر',
    'القيامة',
    'الإنسان',
    'المرسلات',
    'النبأ',
    'النازعات',
    'عبس',
    'التكوير',
    'الانفطار',
    'المطففين',
    'الانشقاق',
    'البروج',
    'الطارق',
    'الأعلى',
    'الغاشية',
    'الفجر',
    'البلد',
    'الشمس',
    'الليل',
    'الضحى',
    'الشرح',
    'التين',
    'العلق',
    'القدر',
    'البينة',
    'الزلزلة',
    'العاديات',
    'القارعة',
    'التكاثر',
    'العصر',
    'الهمزة',
    'الفيل',
    'قريش',
    'الماعون',
    'الكوثر',
    'الكافرون',
    'النصر',
    'المسد',
    'الإخلاص',
    'الفلق',
    'الناس',
  ];

  static const List<int> ayahCounts = [
    7, 286, 200, 176, 120, 165, 206, 75, 129, 109, 123, 111, 43, 52, 99, 128,
    111, 110, 98, 135, 112, 78, 118, 64, 77, 227, 93, 88, 69, 60, 34, 30, 73,
    54, 45, 83, 182, 88, 75, 85, 54, 53, 89, 59, 37, 35, 38, 29, 18, 45, 60,
    49, 62, 55, 78, 96, 29, 22, 24, 13, 14, 11, 11, 18, 12, 12, 30, 52, 52, 44,
    28, 28, 20, 56, 40, 31, 50, 40, 46, 42, 29, 19, 36, 25, 22, 17, 19, 26, 30,
    20, 15, 21, 11, 8, 8, 19, 5, 8, 8, 11, 11, 8, 3, 9, 5, 4, 7, 3, 6, 3, 5, 4,
    5, 6,
  ];

  static int ayahCountForSurahId(int id) {
    if (id < 1 || id > ayahCounts.length) return 1;
    return ayahCounts[id - 1];
  }

  static int ayahCountForSurahName(String name) {
    final idx = indexOfArabic(name.trim());
    if (idx < 0) return 286;
    return ayahCounts[idx];
  }

  /// Latin (API) name → Arabic display name. Normalises diacritics/case so the
  /// backend's `Al-Fātiḥah`, `Al-Fatiha`, `al-fatiha` all resolve.
  static const Map<String, String> _latinToArabic = {
    'al-fatihah': 'الفاتحة',
    'al-baqarah': 'البقرة',
    'ali-imran': 'آل عمران',
    'an-nisa': 'النساء',
    'al-maidah': 'المائدة',
    'al-anam': 'الأنعام',
    'al-araf': 'الأعراف',
    'al-anfal': 'الأنفال',
    'at-tawbah': 'التوبة',
    'at-tawba': 'التوبة',
    'yunus': 'يونس',
    'hud': 'هود',
    'yusuf': 'يوسف',
    'ar-rad': 'الرعد',
    'ibrahim': 'إبراهيم',
    'al-hijr': 'الحجر',
    'an-nahl': 'النحل',
    'al-isra': 'الإسراء',
    'al-kahf': 'الكهف',
    'maryam': 'مريم',
    'ta-ha': 'طه',
    'al-anbiya': 'الأنبياء',
    'al-hajj': 'الحج',
    'al-muminun': 'المؤمنون',
    'an-nur': 'النور',
    'al-furqan': 'الفرقان',
    'ash-shuara': 'الشعراء',
    'an-naml': 'النمل',
    'al-qasas': 'القصص',
    'al-ankabut': 'العنكبوت',
    'ar-rum': 'الروم',
    'luqman': 'لقمان',
    'as-sajdah': 'السجدة',
    'al-ahzab': 'الأحزاب',
    'saba': 'سبأ',
    'sabae': 'سبأ',
    'fatir': 'فاطر',
    'ya-sin': 'يس',
    'yasin': 'يس',
    'as-saffat': 'الصافات',
    'sad': 'ص',
    'az-zumar': 'الزمر',
    'ghafir': 'غافر',
    'fussilat': 'فصلت',
    'ash-shura': 'الشورى',
    'ash-shuraa': 'الشورى',
    'az-zukhruf': 'الزخرف',
    'ad-dukhani': 'الدخان',
    'ad-dukhān': 'الدخان',
    'ad-dukhan': 'الدخان',
    'al-jathiyah': 'الجاثية',
    'al-ahqaf': 'الأحقاف',
    'muhammad': 'محمد',
    'al-fath': 'الفتح',
    'al-hujurat': 'الحجرات',
    'qaf': 'ق',
    'adh-dhariyat': 'الذاريات',
    'at-tur': 'الطور',
    'an-najm': 'النجم',
    'al-qamar': 'القمر',
    'ar-rahman': 'الرحمن',
    'al-waqiah': 'الواقعة',
    'al-hadid': 'الحديد',
    'al-mujadilah': 'المجادلة',
    'al-hashr': 'الحشر',
    'al-mumtahanah': 'الممتحنة',
    'as-saff': 'الصف',
    'al-jumuah': 'الجمعة',
    'al-munafiqun': 'المنافقون',
    'at-taghabun': 'التغابن',
    'at-talaq': 'الطلاق',
    'at-tahrim': 'التحريم',
    'al-mulk': 'الملك',
    'al-qalam': 'القلم',
    'al-haqqah': 'الحاقة',
    'al-maarij': 'المعارج',
    'nuh': 'نوح',
    'al-jinn': 'الجن',
    'al-muzzammil': 'المزمل',
    'al-muddaththir': 'المدثر',
    'al-qiyamah': 'القيامة',
    'al-insan': 'الإنسان',
    'al-mursalat': 'المرسلات',
    'an-naba': 'النبأ',
    'an-naziat': 'النازعات',
    'abasa': 'عبس',
    'at-takwir': 'التكوير',
    'al-infitar': 'الانفطار',
    'al-mutaffifin': 'المطففين',
    'al-inshiqaq': 'الانشقاق',
    'al-buruj': 'البروج',
    'at-tariq': 'الطارق',
    'ala': 'الأعلى',
    'al-ghashiyah': 'الغاشية',
    'al-fajr': 'الفجر',
    'al-balad': 'البلد',
    'ash-shams': 'الشمس',
    'al-layl': 'الليل',
    'ad-duha': 'الضحى',
    'ash-sharh': 'الشرح',
    'at-tin': 'التين',
    'al-alaq': 'العلق',
    'al-qadr': 'القدر',
    'al-bayyinah': 'البينة',
    'az-zalzalah': 'الزلزلة',
    'al-adiyat': 'العاديات',
    'al-qariah': 'القارعة',
    'at-takathur': 'التكاثر',
    'al-asr': 'العصر',
    'al-humazah': 'الهمزة',
    'al-fil': 'الفيل',
    'quraysh': 'قريش',
    'al-maun': 'الماعون',
    'al-kawthar': 'الكوثر',
    'al-kafirun': 'الكافرون',
    'an-nasr': 'النصر',
    'al-masasad': 'المسد',
    'al-lahab': 'المسد',
    'al-ikhlas': 'الإخلاص',
    'al-falaq': 'الفلق',
    'an-nas': 'الناس',
  };

  static String _stripDiacritics(String input) {
    const map = <String, String>{
      'ā': 'a', 'á': 'a', 'à': 'a', 'â': 'a', 'ä': 'a',
      'ī': 'i', 'í': 'i', 'ì': 'i', 'î': 'i', 'ï': 'i',
      'ū': 'u', 'ú': 'u', 'ù': 'u', 'û': 'u', 'ü': 'u',
      'ē': 'e', 'é': 'e', 'è': 'e', 'ê': 'e', 'ë': 'e',
      'ō': 'o', 'ó': 'o', 'ò': 'o', 'ô': 'o', 'ö': 'o',
      'ḥ': 'h', 'Ḥ': 'h', 'ṣ': 's', 'Ṣ': 's', 'ḍ': 'd', 'Ḍ': 'd',
      'ṭ': 't', 'Ṭ': 't', 'ẓ': 'z', 'Ẓ': 'z',
      '‘': '', '’': '', 'ʻ': '', '`': '', "'": '', '-': ' ', '_': ' ',
    };
    final buffer = StringBuffer();
    for (final rune in input.runes) {
      final ch = String.fromCharCode(rune);
      buffer.write(map[ch] ?? ch);
    }
    return buffer.toString();
  }

  static String _key(String raw) {
    var s = _stripDiacritics(raw).toLowerCase().trim();
    s = s.replaceAll(RegExp(r'[^a-z0-9\s]'), ' ');
    s = s.replaceAll(RegExp(r'\s+'), '-').trim();
    while (s.contains('--')) {
      s = s.replaceAll('--', '-');
    }
    return s;
  }

  /// Translate an API surah name to Arabic for display. Falls back to the
  /// original string when no mapping exists (D7).
  static String toArabic(String apiName) {
    if (apiName.isEmpty) return apiName;
    if (RegExp(r'[\u0600-\u06FF]').hasMatch(apiName)) return apiName;
    return _latinToArabic[_key(apiName)] ?? apiName;
  }

  /// Index (0-based) of an Arabic surah name, or -1.
  static int indexOfArabic(String arabicName) => arabic.indexOf(arabicName);

  static String at(int index) =>
      index >= 0 && index < arabic.length ? arabic[index] : 'سورة ${index + 1}';
}
