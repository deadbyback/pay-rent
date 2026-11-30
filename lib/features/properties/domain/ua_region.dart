/// A first-level division of Ukraine: an oblast, Crimea, or one of the two
/// cities with special status. [code] is ISO 3166-2:UA, for example `UA-30`
/// for Kyiv; the supplier directory names regions by these codes.
enum UaRegion {
  vinnytsia(
    'UA-05',
    'Вінницька область',
    'Винницкая область',
    'Vinnytsia Oblast',
  ),
  volyn('UA-07', 'Волинська область', 'Волынская область', 'Volyn Oblast'),
  dnipropetrovsk(
    'UA-12',
    'Дніпропетровська область',
    'Днепропетровская область',
    'Dnipropetrovsk Oblast',
  ),
  donetsk('UA-14', 'Донецька область', 'Донецкая область', 'Donetsk Oblast'),
  zhytomyr(
    'UA-18',
    'Житомирська область',
    'Житомирская область',
    'Zhytomyr Oblast',
  ),
  zakarpattia(
    'UA-21',
    'Закарпатська область',
    'Закарпатская область',
    'Zakarpattia Oblast',
  ),
  zaporizhzhia(
    'UA-23',
    'Запорізька область',
    'Запорожская область',
    'Zaporizhzhia Oblast',
  ),
  ivanoFrankivsk(
    'UA-26',
    'Івано-Франківська область',
    'Ивано-Франковская область',
    'Ivano-Frankivsk Oblast',
  ),
  kyivCity('UA-30', 'Київ', 'Киев', 'Kyiv'),
  kyiv('UA-32', 'Київська область', 'Киевская область', 'Kyiv Oblast'),
  kirovohrad(
    'UA-35',
    'Кіровоградська область',
    'Кировоградская область',
    'Kirovohrad Oblast',
  ),
  sevastopol('UA-40', 'Севастополь', 'Севастополь', 'Sevastopol'),
  crimea(
    'UA-43',
    'Автономна Республіка Крим',
    'Автономная Республика Крым',
    'Crimea',
  ),
  luhansk('UA-09', 'Луганська область', 'Луганская область', 'Luhansk Oblast'),
  lviv('UA-46', 'Львівська область', 'Львовская область', 'Lviv Oblast'),
  mykolaiv(
    'UA-48',
    'Миколаївська область',
    'Николаевская область',
    'Mykolaiv Oblast',
  ),
  odesa('UA-51', 'Одеська область', 'Одесская область', 'Odesa Oblast'),
  poltava(
    'UA-53',
    'Полтавська область',
    'Полтавская область',
    'Poltava Oblast',
  ),
  rivne('UA-56', 'Рівненська область', 'Ровенская область', 'Rivne Oblast'),
  sumy('UA-59', 'Сумська область', 'Сумская область', 'Sumy Oblast'),
  ternopil(
    'UA-61',
    'Тернопільська область',
    'Тернопольская область',
    'Ternopil Oblast',
  ),
  kharkiv(
    'UA-63',
    'Харківська область',
    'Харьковская область',
    'Kharkiv Oblast',
  ),
  kherson(
    'UA-65',
    'Херсонська область',
    'Херсонская область',
    'Kherson Oblast',
  ),
  khmelnytskyi(
    'UA-68',
    'Хмельницька область',
    'Хмельницкая область',
    'Khmelnytskyi Oblast',
  ),
  cherkasy(
    'UA-71',
    'Черкаська область',
    'Черкасская область',
    'Cherkasy Oblast',
  ),
  chernivtsi(
    'UA-77',
    'Чернівецька область',
    'Черновицкая область',
    'Chernivtsi Oblast',
  ),
  chernihiv(
    'UA-74',
    'Чернігівська область',
    'Черниговская область',
    'Chernihiv Oblast',
  );

  new(this.code, this.nameUk, this.nameRu, this.nameEn);

  final String code;
  final String nameUk;
  final String nameRu;
  final String nameEn;

  String nameIn(String languageCode) => switch (languageCode) {
    'uk' => nameUk,
    'ru' => nameRu,
    _ => nameEn,
  };

  static UaRegion? byCode(String? code) =>
      values.where((r) => r.code == code).firstOrNull;

  /// The region a geocoder's "administrative area" names, in Ukrainian,
  /// Russian or English: `Київська область`, `місто Київ`, `Kyiv Oblast`,
  /// `Odessa`. `null` when the name is not recognised.
  static UaRegion? fromName(String? name) {
    if (name == null) return null;
    final text = name
        .toLowerCase()
        .replaceAll(RegExp("['’ʼ`]"), '')
        .replaceAll('ё', 'е');
    for (final (stems, region) in _stems) {
      if (stems.any(text.contains)) return region;
    }
    return null;
  }

  // Order matters: the oblast around a city goes before the city
  // («київськ» before «київ»).
  static const _stems = <(List<String>, UaRegion)>[
    (['вінниц', 'винниц', 'vinnyts', 'vinnits'], vinnytsia),
    (['волин', 'волын', 'volyn'], volyn),
    (
      [
        'дніпропетр',
        'днепропетр',
        'dnipropetr',
        'dnepropetr',
        'січеслав',
        'sicheslav',
      ],
      dnipropetrovsk,
    ),
    (['донец', 'донеч', 'donets'], donetsk),
    (['житомир', 'zhytomyr', 'zhitomir'], zhytomyr),
    (['закарпат', 'zakarpat', 'transcarpath'], zakarpattia),
    (['запорі', 'запоро', 'zaporiz', 'zaporoz'], zaporizhzhia),
    (['франків', 'франков', 'frankivsk', 'frankovsk'], ivanoFrankivsk),
    (
      [
        'київськ',
        'киевск',
        'kyiv oblast',
        'kiev oblast',
        'kyivska',
        'kyiv region',
        'kiev region',
      ],
      kyiv,
    ),
    (['київ', 'киев', 'kyiv', 'kiev'], kyivCity),
    (
      [
        'кіровоград',
        'кировоград',
        'кропивниц',
        'kirovohrad',
        'kirovograd',
        'kropyvnyts',
      ],
      kirovohrad,
    ),
    (['севастоп', 'sevastop'], sevastopol),
    (['крим', 'крым', 'crimea', 'krym'], crimea),
    (['луган', 'luhansk', 'lugansk'], luhansk),
    (['львів', 'львов', 'lviv', 'lvov'], lviv),
    (['миколаїв', 'николаев', 'mykolaiv', 'nikolaev'], mykolaiv),
    (['одес', 'odes'], odesa),
    (['полтав', 'poltav'], poltava),
    (['рівнен', 'рівне', 'ровен', 'ровно', 'rivne', 'rovno'], rivne),
    (['сумськ', 'сумск', 'суми', 'сумы', 'sumy', 'sumsk'], sumy),
    (['терноп', 'ternop'], ternopil),
    (['харків', 'харьков', 'kharkiv', 'kharkov'], kharkiv),
    (['херсон', 'kherson'], kherson),
    (['хмельниц', 'khmelnyts', 'khmelnits'], khmelnytskyi),
    (['черкас', 'cherkas'], cherkasy),
    (['чернівец', 'черновиц', 'chernivts', 'chernovts'], chernivtsi),
    (['чернігів', 'чернигов', 'chernihiv', 'chernigov'], chernihiv),
  ];
}

/// Where a property is, as far as choosing suppliers goes.
class PropertyArea {
  const new({this.region, this.city});

  final UaRegion? region;

  /// The settlement's name in Ukrainian, as the geocoder gave it.
  final String? city;

  bool get isEmpty => region == null && (city == null || city!.isEmpty);
}

const _alphabet =
    'абвгґдеёєжзиіїйклмнопрстуфхцчшщъыьэюяabcdefghijklmnopqrstuvwxyz';

/// Alphabetical order for Ukrainian, Russian and English names. Plain
/// code-unit order puts `І` and `Є` before `А`.
int compareCyrillic(String a, String b) {
  final x = a.toLowerCase();
  final y = b.toLowerCase();
  final length = x.length < y.length ? x.length : y.length;
  for (var i = 0; i < length; i++) {
    if (x[i] == y[i]) continue;
    final ix = _alphabet.indexOf(x[i]);
    final iy = _alphabet.indexOf(y[i]);
    if (ix >= 0 && iy >= 0) return ix.compareTo(iy);
    return x[i].compareTo(y[i]);
  }
  return x.length.compareTo(y.length);
}
