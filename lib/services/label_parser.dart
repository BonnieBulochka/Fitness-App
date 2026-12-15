import '../models/food.dart';

/// Result of reading a nutrition label. Any field may be null if not found;
/// the user always reviews and corrects values before saving.
class ParsedLabel {
  final double? kcal;
  final double? protein;
  final double? fat;
  final double? carbs;
  final double? sugar;
  final double? fiber;

  /// Product name and brand, when the AI read the label.
  final String? name;
  final String? brand;

  const ParsedLabel({this.kcal, this.protein, this.fat, this.carbs, this.sugar, this.fiber, this.name, this.brand});

  /// The answer of the AI label reader; anything out of range is dropped.
  factory ParsedLabel.fromAi(Map<String, dynamic> j) {
    double? n(String k, double max) {
      final v = j[k];
      return v is num && v >= 0 && v <= max ? v.toDouble() : null;
    }

    String? t(String k) {
      final v = j[k];
      return v is String && v.trim().isNotEmpty ? v.trim() : null;
    }

    return ParsedLabel(
      kcal: n('kcal', 950),
      protein: n('protein', 100),
      fat: n('fat', 100),
      carbs: n('carbs', 100),
      sugar: n('sugar', 100),
      fiber: n('fiber', 100),
      name: t('name'),
      brand: t('brand'),
    );
  }

  bool get isEmpty => [kcal, protein, fat, carbs, sugar, fiber].every((v) => v == null);

  /// All four values the product form requires were found.
  bool get complete => kcal != null && protein != null && fat != null && carbs != null;

  /// Calories roughly match 4/4/9 kcal per gram of protein/carbs/fat, so the
  /// reading is very likely right (fibre and alcohol explain small gaps).
  bool get plausible {
    if (!complete) return false;
    final fromMacros = protein! * 4 + carbs! * 4 + fat! * 9;
    return (kcal! - fromMacros).abs() <= 25 + kcal! * 0.15;
  }

  int get found => [kcal, protein, fat, carbs].where((v) => v != null).length;

  /// Keeps values seen earlier when this reading missed them.
  ParsedLabel merge(ParsedLabel? earlier) => earlier == null
      ? this
      : ParsedLabel(
          kcal: kcal ?? earlier.kcal,
          protein: protein ?? earlier.protein,
          fat: fat ?? earlier.fat,
          carbs: carbs ?? earlier.carbs,
          sugar: sugar ?? earlier.sugar,
          fiber: fiber ?? earlier.fiber,
          name: name ?? earlier.name,
          brand: brand ?? earlier.brand,
        );

  bool sameAs(ParsedLabel o) => kcal == o.kcal && protein == o.protein && fat == o.fat && carbs == o.carbs;

  Macros toMacros() =>
      Macros(kcal: kcal ?? 0, protein: protein ?? 0, fat: fat ?? 0, carbs: carbs ?? 0, sugar: sugar, fiber: fiber);
}

/// A piece of a label with at most one nutrient in it.
class _Segment {
  const _Segment(this.text, {this.listy = false, this.alone = true});
  final String text;

  /// From what looks like an ingredient list.
  final bool listy;

  /// The only (or last) one of its line: its value may be on the next line.
  final bool alone;
}

/// Parses OCR text of nutrition information: tables (EU "per 100 g" and US
/// style) and plain running text ("белки – 12 г, жиры – 5 г"), in most
/// languages of Europe and Asia.
///
/// Lines naming several nutrients are cut into one segment per nutrient.
/// Every segment yields a candidate; the best one wins. Ingredient lists
/// ("sugar, palm fat, whey protein 3%") and %RI columns are scored down, and
/// the per-100 g column (the first number with a "g") is preferred.
class NutritionLabelParser {
  static const _gram = r'(?:g|gr|г|гр|克|公克|グラム|그램|غ|غرام|جم|ג|גרם|ก\.?|กรัม)';
  static const _ml = r'(?:ml|мл|毫升|مل|มล)';
  static const _kcalUnit = r'(?:kcal|kkal|ккал|千卡|大卡|キロカロリー|킬로칼로리|سعر(?:ة|ات)? حراري(?:ة)?|กิโลแคลอรี)';
  static const _kjUnit = r'(?:kj|кдж|千焦|キロジュール|كيلوجول|ك\.?ج)';
  static const _num = r'(\d+(?:[.,]\d+)?)';

  static RegExp _re(String p) => RegExp(p, caseSensitive: false, unicode: true);

  static final _kcal = _re('$_num\\s*$_kcalUnit');
  static final _kcalFirst = _re('$_kcalUnit\\)?\\s*[:=–—-]?\\s*$_num(?!\\s*(?:$_kjUnit|%))');
  static final _kj = _re('$_num\\s*$_kjUnit');
  static final _kcalWord = _re(_kcalUnit);
  static final _kjWord = _re(_kjUnit);
  static final _pair = RegExp(r'(\d+(?:[.,]\d+)?)\s*/\s*(\d+(?:[.,]\d+)?)');
  static final _amount = _re('(<\\s*)?$_num\\s*(mg|мг|毫克|mcg|µg|мкг|%|$_kcalUnit|$_kjUnit|$_gram(?!\\p{L}))?');
  static final _per100 = _re('(?:per|pro|pour|je|for|in|par|por|на|в|/|每|لكل)?\\s*100\\s*(?:$_gram|$_ml)(?!\\p{L})');
  static final _digit = RegExp(r'\d');
  static final _letter = _re(r'\p{L}');
  static final _numberBefore = RegExp(r'\d+(?:[.,]\d+)?\s*$');

  // Order matters: "of which sugars" must win over "carbohydrate",
  // "saturates" over "fat".
  static const _keywords = <String, List<String>>{
    'skip': [
      'saturat', 'gesättigt', 'gesattigt', 'satur', 'trans', 'mono', 'poly', 'insatur', 'unsatur', 'verzadigd', //
      'salt', 'sodium', 'salz', 'sel ', 'sale', 'sal ', 'zout', 'cholesterol', 'vitamin', 'calcium', 'iron',
      'starch', 'stärke', 'polyol', 'omega',
      // Russian, Ukrainian, Bulgarian, Serbian
      'насыщенн', 'насичен', 'наситен', 'zasićen', 'zasicen', 'кислот', 'соль', 'соли', 'сіль', 'солі', 'натри',
      'натрі', 'холестерин', 'витамин', 'вітамін', 'кальци', 'крахмал', 'полиол', 'влаг',
      // Polish, Czech, Slovak, Hungarian, Romanian, Baltic, Nordic, Turkish, Greek
      'nasycone', 'nasycen', 'nasýten', 'sůl', 'soľ', 'sól', 'telített', 'só ', 'sare', 'saturaț', 'druska', 'sočiųjų',
      'sāls', 'sool', 'küllast', 'suola', 'tyydytt', 'mättat', 'mættet', 'mettet', 'doymuş', 'tuz', 'κορεσμέν', 'αλάτι',
      // Asian languages, Arabic, Hebrew
      '饱和', '飽和', '反式', '钠', '鈉', '食塩', 'ナトリウム', '포화', '트랜스', '나트륨', '콜레스테롤', 'مشبع', 'متحول', 'صوديوم',
      'ملح', 'כולסטרול', 'רווי', 'נתרן', 'อิ่มตัว', 'โซเดียม', 'bão hòa', 'natri', 'jenuh',
    ],
    'sugar': [
      'sugar', 'zucker', 'sucre', 'zucch', 'azúcar', 'azucar', 'açúcar', 'acucar', 'suiker', //
      'сахар', 'цукр', 'цукор', 'захар', 'šećer', 'secer', 'шећер', 'cukr', 'cukier', 'cukor', 'zahăr', 'zaharuri',
      'zahar', 'cukrų', 'cukrū', 'cukuri', 'suhkr', 'sokere', 'socker', 'sukker', 'şeker', 'σάκχαρα', 'ζάχαρ',
      '糖质', '糖質', '糖分', '糖', '糖類', '당류', 'سكر', 'סוכר', 'น้ำตาล', 'đường', 'gula',
    ],
    'fiber': [
      'fibre', 'fiber', 'ballaststoff', 'fibra', 'vezel', 'voedingsvezel', //
      'клетчатк', 'пищевые волокна', 'пищевых волокон', 'волокна', 'клітковин', 'влакнин', 'vlakna', 'błonnik',
      'blonnik',
      'vláknin',
      'vlaknin',
      'rost',
      'fibr',
      'skaidul',
      'šķiedr',
      'kiudain',
      'ravintokuitu',
      'kostfiber',
      'kostfibre',
      'lif ', 'εδώδιμες ίνες', '膳食纤维', '膳食纖維', '食物繊維', '식이섬유', 'ألياف', 'סיבים', 'ใยอาหาร', 'chất xơ', 'serat',
    ],
    'protein': [
      'protein', 'eiweiß', 'eiweiss', 'eiweib', 'protéine', 'proteíne', 'proteína', 'eiwit', //
      'белк', 'белок', 'протеин', 'білк', 'білок', 'белтъ', 'proteini', 'беланчев', 'białk', 'bialk', 'bílkovin',
      'bielkovin', 'fehérje', 'proteine', 'baltym', 'olbaltumviel', 'valgud', 'valku', 'proteiini', 'πρωτε',
      '蛋白质', '蛋白質', 'たんぱく質', 'タンパク質', '단백질', 'بروتين', 'חלבון', 'โปรตีน', 'chất đạm', 'đạm',
    ],
    'carbs': [
      'carbohydrate', 'carb', 'kohlenhydrat', 'glucides', 'carboidrati', 'hidratos', 'koolhydra', 'glúcidos', //
      'углевод', 'вуглевод', 'въглехидрат', 'угљени хидрати', 'ugljeni hidrati', 'ugljikohidrat', 'węglowodan',
      'weglowodan', 'sacharid', 'szénhidrát', 'glucide', 'carbohidra', 'angliavand', 'ogļhidrāt', 'süsivesik',
      'hiilihydraa', 'kolhydrat', 'kulhydrat', 'karbohydrat', 'karbonhidrat', 'υδατάνθρακ', '碳水化合物', '炭水化物',
      '탄수화물', 'كربوهيدرات', 'כרבוהידרט', 'פחמימות', 'คาร์โบไฮเดรต', 'tinh bột', 'karbohidrat',
    ],
    'fat': [
      'fat',
      'fett',
      'matières grasses',
      'matieres grasses',
      'lipides',
      'grassi',
      'grasas',
      'gordura',
      'lipid',
      'vet', //
      'жир', 'мазнин', 'масти', 'masti', 'tłuszcz', 'tluszcz', 'tuk', 'zsír', 'grăsimi', 'grasimi', 'riebal', 'tauki',
      'rasv',
      'rasva',
      'yağ',
      'λιπαρ',
      '脂肪',
      '脂質',
      '지방',
      'دهون',
      'الدهون',
      'שומן',
      'שומנים',
      'ไขมัน',
      'chất béo',
      'lemak',
    ],
    'kcal': [
      'energy', 'calorie', 'energie', 'énergie', 'energia', 'energía', 'brennwert', 'valeur énerg', 'kcal', //
      'энерг',
      'калори',
      'ккал',
      'енерг',
      'калорі',
      'калорий',
      'energij',
      'energetyczna',
      'energi',
      'enerji',
      'ενέργεια',
      '能量', '热量', '熱量', 'エネルギー', '열량', '칼로리', 'طاقة', 'سعرات', 'אנרגיה', 'קלוריות', 'พลังงาน', 'năng lượng', 'kalori',
    ],
  };

  /// Letters before a short word mean it is the middle of another one.
  static final _finder = _re(
    [
          for (final words in _keywords.values)
            for (final w in words) w,
        ]
        .map(
          (w) => w.trim().length <= 4 && _re(r'^[\p{Script=Latin}\p{Script=Cyrillic} ]+$').hasMatch(w)
              ? '(?<!\\p{L})${RegExp.escape(w)}'
              : RegExp.escape(w),
        )
        .join('|'),
  );

  static double _toDouble(String s) => double.parse(s.replaceAll(',', '.'));

  /// Fixes the usual OCR slips in numbers: O (Latin or Cyrillic) for 0, l or
  /// I for 1, З for 3.
  static String _fixDigits(String line) => line
      .replaceAllMapped(RegExp(r'(?<=\d)[oOоО](?=[\d.,\sgGгГ%]|$)'), (_) => '0')
      .replaceAllMapped(RegExp(r'(?<=^|[\s(<–-])[oOоО](?=[.,]\d)'), (_) => '0')
      .replaceAllMapped(RegExp(r'(?<=\d[.,]?)[З](?=[\d.,\sгГ]|$)'), (_) => '3')
      .replaceAllMapped(RegExp(r'(?<=\d)[lI](?=[\d.,]|\s*g\b)'), (_) => '1')
      .replaceAllMapped(RegExp(r'(?<=^|[\s(<])[lI](?=[.,]?\d)'), (_) => '1');

  static String? _classify(String line) {
    final found = {for (final m in _finder.allMatches(line)) m.group(0)!.toLowerCase()};
    if (found.isEmpty) return null;
    for (final entry in _keywords.entries) {
      if (entry.value.any((w) => found.contains(w) || found.any((f) => f.contains(w)))) return entry.key;
    }
    return null;
  }

  static bool _hasAmount(String s) => _digit.hasMatch(s.replaceAll(_per100, ' '));

  /// "Белки/жиры/углеводы: 12/5/60 г": three or more names together, then as
  /// many numbers. The rest of the line is cut up as usual.
  static List<_Segment>? _listed(String line, List<Match> all) {
    final names = <Match>[];
    for (final m in all) {
      if (names.isNotEmpty && _digit.hasMatch(line.substring(names.last.end, m.start))) break;
      names.add(m);
    }
    final keys = [for (final m in names) _classify(m.group(0)!)];
    if (keys.length < 3 || keys.toSet().length != keys.length || keys.contains('skip')) return null;
    final rest = line.substring(names.last.end).replaceAll(_per100, ' ');
    final numbers = _amount.allMatches(rest).take(keys.length).toList();
    if (numbers.length != keys.length) return null;
    for (var i = 1; i < numbers.length; i++) {
      if (_letter.hasMatch(rest.substring(numbers[i - 1].end, numbers[i].start))) return null;
    }
    return [
      for (var i = 0; i < keys.length; i++)
        _Segment('${names[i].group(0)} ${numbers[i].group(2)} ${keys[i] == 'kcal' ? 'kcal' : 'g'}', alone: false),
      ..._split(rest.substring(numbers.last.end)),
    ];
  }

  /// One segment per nutrient named in [line].
  static List<_Segment> _split(String line) {
    final plain = line.replaceAll(_per100, ' ');
    final numbers = _amount.allMatches(plain).length;
    final commas = ','.allMatches(line).length - RegExp(r'\d,\d').allMatches(line).length;
    final all = _finder.allMatches(line).toList();
    // An ingredient list, not nutrition: many commas, few amounts.
    final listy = all.length <= 1 ? commas >= 2 || line.length > 70 : commas >= 2 && numbers < all.length;
    if (all.length < 2) return [_Segment(line, listy: listy)];
    if (_listed(line, all) case final s?) return s;

    // Names with neither a number nor a separator between them are one
    // phrase ("saturated fat", "насыщенные жирные кислоты").
    final phrases = <(int, int)>[];
    var lastKey = '';
    for (final m in all) {
      final key = _classify(m.group(0)!)!;
      // "340 kcal": the number belongs to the unit after it.
      final number = key == 'kcal' ? _numberBefore.firstMatch(line.substring(0, m.start)) : null;
      final start = number?.start ?? m.start;
      if (phrases.isNotEmpty &&
          ((key == 'kcal' && lastKey == 'kcal') ||
              !RegExp(r'[\d,;•|·]').hasMatch(line.substring(phrases.last.$2, m.start)))) {
        phrases[phrases.length - 1] = (phrases.last.$1, m.end);
      } else {
        phrases.add((start, m.end));
      }
      lastKey = key;
    }
    if (phrases.length == 1) return [_Segment(line, listy: listy)];

    // "12 g protein, 5 g fat": the amount comes before the name.
    final before = _hasAmount(line.substring(0, phrases.first.$1)) && !_hasAmount(line.substring(phrases.last.$2));
    if (before) {
      var from = 0;
      return [
        for (final (_, end) in phrases)
          () {
            final s = _Segment(line.substring(from, end), listy: listy, alone: false);
            from = end;
            return s;
          }(),
      ];
    }
    return [
      if (phrases.first.$1 > 0) _Segment(line.substring(0, phrases.first.$1), listy: listy, alone: false),
      for (var i = 0; i < phrases.length; i++)
        _Segment(
          line.substring(phrases[i].$1, i + 1 < phrases.length ? phrases[i + 1].$1 : line.length),
          listy: listy,
          alone: i == phrases.length - 1,
        ),
    ];
  }

  /// The gram amount in [line]: the first number with "g", otherwise the
  /// first plain number. Percentages, mg and energy are ignored.
  static (double, bool)? _grams(String line) {
    final cleaned = line.replaceAll(_per100, ' ');
    (double, bool)? plain;
    for (final m in _amount.allMatches(cleaned)) {
      final unit = m.group(3)?.toLowerCase();
      final isGram = unit != null && _re('^$_gram\$').hasMatch(unit);
      if (unit != null && !isGram) continue;
      // Part of a word, e.g. "B12" or "E330" (not in scripts without spaces).
      if (m.start > 0 && _re(r'[\p{Script=Latin}\p{Script=Cyrillic}]').hasMatch(cleaned[m.start - 1])) continue;
      final v = _toDouble(m.group(2)!);
      if (isGram) return (v, true);
      plain ??= (v, false);
    }
    return plain;
  }

  static double? _energy(List<_Segment> segments, int i) {
    final line = segments[i].text;
    final next = !segments[i].alone
        ? const <String>[]
        : segments
              .skip(i + 1)
              .take(2)
              .map((s) => s.text)
              .takeWhile((t) => const [null, 'kcal'].contains(_classify(t)))
              .toList();
    for (final l in [line, ...next]) {
      final kcal = _kcal.firstMatch(l);
      if (kcal != null) return _toDouble(kcal.group(1)!);
    }
    // "Energy kJ/kcal 1046/250", in either order.
    final kjAt = line.indexOf(_kjWord), kcalAt = line.indexOf(_kcalWord);
    if (kjAt >= 0 && kcalAt >= 0) {
      final pair = _pair.firstMatch(line.replaceAll(_per100, ' '));
      if (pair != null) return _toDouble(pair.group(kjAt < kcalAt ? 2 : 1)!);
    }
    // "ккал: 340"
    final after = _kcalFirst.firstMatch(line.replaceAll(_per100, ' '));
    if (after != null) return _toDouble(after.group(1)!);
    for (final l in [line, ...next.take(1)]) {
      final kj = _kj.firstMatch(l);
      if (kj != null) return (_toDouble(kj.group(1)!) / 4.184).roundToDouble();
    }
    // US style: "Calories 250"; "калорийность 250".
    if (_re('calories|калорі?ий?ност|سعرات|קלוריות|칼로리').hasMatch(line)) return _grams(line)?.$1;
    return null;
  }

  static ParsedLabel parse(String text) {
    final lines = [
      for (final l in text.split(RegExp(r'[\r\n]+')))
        if (l.trim().isNotEmpty) ..._split(_fixDigits(l.trim())),
    ];
    final best = <String, (double value, int score)>{};
    var energyAt = -1;

    void offer(String key, double value, int score) {
      final cur = best[key];
      if (cur == null || score > cur.$2) best[key] = (value, score);
    }

    for (var i = 0; i < lines.length; i++) {
      final line = lines[i].text;
      final key = _classify(line);
      if (key == null || key == 'skip') continue;
      var score = (lines[i].listy ? -4 : 0) + (energyAt >= 0 && i > energyAt ? 2 : 0);

      if (key == 'kcal') {
        final e = _energy(lines, i);
        if (e != null && e <= 950) {
          offer('kcal', e, score + 3);
          if (energyAt < 0) energyAt = i;
        }
        continue;
      }

      // Value on the same line, otherwise on the next line (OCR often
      // splits label and value).
      var g = _grams(line);
      if (g == null && lines[i].alone && i + 1 < lines.length && _classify(lines[i + 1].text) == null) {
        g = _grams(lines[i + 1].text);
        score -= 1;
      }
      if (g == null || g.$1 > 100) continue;
      offer(key, g.$1, score + (g.$2 ? 3 : 0));
    }

    double? v(String k) => best[k]?.$1;
    final carbs = v('carbs');
    var sugar = v('sugar');
    if (sugar != null && carbs != null && sugar > carbs) sugar = null;
    return ParsedLabel(
      kcal: v('kcal'),
      protein: v('protein'),
      fat: v('fat'),
      carbs: carbs,
      sugar: sugar,
      fiber: v('fiber'),
    );
  }
}

/// Live scanning reads many frames. Each value is decided by vote, so one
/// misread frame can't stick.
class LabelVotes {
  final _votes = <String, Map<double, int>>{};
  int frames = 0;

  void add(ParsedLabel r) {
    frames++;
    for (final (k, v) in [
      ('kcal', r.kcal),
      ('protein', r.protein),
      ('fat', r.fat),
      ('carbs', r.carbs),
      ('sugar', r.sugar),
      ('fiber', r.fiber),
    ]) {
      if (v == null) continue;
      final m = _votes.putIfAbsent(k, () => {});
      m[v] = (m[v] ?? 0) + 1;
    }
  }

  double? _top(String k) {
    final m = _votes[k];
    if (m == null || m.isEmpty) return null;
    return m.entries.reduce((a, b) => b.value > a.value ? b : a).key;
  }

  int count(String k) {
    final top = _top(k);
    return top == null ? 0 : _votes[k]![top]!;
  }

  ParsedLabel get best => ParsedLabel(
    kcal: _top('kcal'),
    protein: _top('protein'),
    fat: _top('fat'),
    carbs: _top('carbs'),
    sugar: _top('sugar'),
    fiber: _top('fiber'),
  );

  /// The four main values were read the same way at least [times] times.
  bool agreed(int times) => ['kcal', 'protein', 'fat', 'carbs'].every((k) => count(k) >= times);
}
