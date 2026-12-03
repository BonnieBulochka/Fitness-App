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

  const ParsedLabel({this.kcal, this.protein, this.fat, this.carbs, this.sugar, this.fiber});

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
        );

  bool sameAs(ParsedLabel o) => kcal == o.kcal && protein == o.protein && fat == o.fat && carbs == o.carbs;

  Macros toMacros() =>
      Macros(kcal: kcal ?? 0, protein: protein ?? 0, fat: fat ?? 0, carbs: carbs ?? 0, sugar: sugar, fiber: fiber);
}

/// Parses OCR text of a nutrition facts table (EU "per 100 g" and US style;
/// English, German, French, Italian, Spanish, Portuguese and Dutch).
///
/// Every line that names a nutrient yields a candidate; the best one wins.
/// Lines from the ingredient list ("sugar, palm fat, whey protein 3%") and
/// %RI columns are scored down, and the per-100 g column (the first number
/// with a "g") is preferred.
class NutritionLabelParser {
  static final _kcal = RegExp(r'(\d+(?:[.,]\d+)?)\s*kcal', caseSensitive: false);
  static final _kj = RegExp(r'(\d+(?:[.,]\d+)?)\s*kj', caseSensitive: false);
  static final _kjSlashKcal = RegExp(r'(\d+(?:[.,]\d+)?)\s*/\s*(\d+(?:[.,]\d+)?)');
  static final _amount = RegExp(r'(<\s*)?(\d+(?:[.,]\d+)?)\s*(mg|g|%|kcal|kj)?', caseSensitive: false);
  static final _per100 = RegExp(r'(per|pro|pour|je|for|in|par|por|/)?\s*100\s*(g|ml)\b', caseSensitive: false);

  // Order matters: "of which sugars" must win over "carbohydrate",
  // "saturates" over "fat".
  static const _keywords = <String, List<String>>{
    'skip': [
      'saturat', 'gesättigt', 'gesattigt', 'satur', 'trans', 'mono', 'poly', 'insatur', 'verzadigd', //
      'salt', 'sodium', 'salz', 'sel ', 'sale', 'sal ', 'zout', 'cholesterol', 'vitamin', 'calcium', 'iron',
    ],
    'sugar': ['sugar', 'zucker', 'sucre', 'zucch', 'azúcar', 'azucar', 'açúcar', 'acucar', 'suiker'],
    'fiber': ['fibre', 'fiber', 'ballaststoff', 'fibra', 'vezel', 'voedingsvezel'],
    'protein': ['protein', 'eiweiß', 'eiweiss', 'eiweib', 'protéine', 'proteíne', 'proteína', 'eiwit'],
    'carbs': ['carbohydrate', 'carb', 'kohlenhydrat', 'glucides', 'carboidrati', 'hidratos', 'koolhydra', 'glúcidos'],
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
      'vet',
    ],
    'kcal': ['energy', 'calorie', 'energie', 'énergie', 'energia', 'energía', 'brennwert', 'valeur énerg', 'kcal'],
  };

  static double _toDouble(String s) => double.parse(s.replaceAll(',', '.'));

  /// Fixes the usual OCR slips in numbers: O for 0, l or I for 1.
  static String _fixDigits(String line) => line
      .replaceAllMapped(RegExp(r'(?<=\d)[oO](?=[\d.,\sgG%]|$)'), (_) => '0')
      .replaceAllMapped(RegExp(r'(?<=^|[\s(<])[oO](?=[.,]\d)'), (_) => '0')
      .replaceAllMapped(RegExp(r'(?<=\d)[lI](?=[\d.,]|\s*g\b)'), (_) => '1')
      .replaceAllMapped(RegExp(r'(?<=^|[\s(<])[lI](?=[.,]?\d)'), (_) => '1');

  static String? _classify(String line) {
    final l = line.toLowerCase();
    for (final entry in _keywords.entries) {
      if (entry.value.any(l.contains)) return entry.key;
    }
    return null;
  }

  /// The gram amount in [line]: the first number with "g", otherwise the
  /// first plain number. Percentages, mg and energy are ignored.
  static (double, bool)? _grams(String line) {
    final cleaned = line.replaceAll(_per100, ' ');
    (double, bool)? plain;
    for (final m in _amount.allMatches(cleaned)) {
      final unit = m.group(3)?.toLowerCase();
      if (unit == '%' || unit == 'mg' || unit == 'kcal' || unit == 'kj') continue;
      // Part of a word, e.g. "B12" or "E330".
      if (m.start > 0 && RegExp(r'[A-Za-z]').hasMatch(cleaned[m.start - 1])) continue;
      final v = _toDouble(m.group(2)!);
      if (unit == 'g') return (v, true);
      plain ??= (v, false);
    }
    return plain;
  }

  static double? _energy(List<String> lines, int i) {
    final line = lines[i];
    for (final l in [line, if (i + 1 < lines.length) lines[i + 1], if (i + 2 < lines.length) lines[i + 2]]) {
      final kcal = _kcal.firstMatch(l);
      if (kcal != null) return _toDouble(kcal.group(1)!);
    }
    // "Energy kJ/kcal 1046/250"
    if (RegExp('kj', caseSensitive: false).hasMatch(line) && line.toLowerCase().contains('kcal')) {
      final pair = _kjSlashKcal.firstMatch(line.replaceAll(_per100, ' '));
      if (pair != null) return _toDouble(pair.group(2)!);
    }
    final kj = _kj.firstMatch(line) ?? (i + 1 < lines.length ? _kj.firstMatch(lines[i + 1]) : null);
    if (kj != null) return (_toDouble(kj.group(1)!) / 4.184).roundToDouble();
    // US style: "Calories 250"
    if (line.toLowerCase().contains('calories')) {
      final n = _grams(line);
      if (n != null) return n.$1;
    }
    return null;
  }

  static ParsedLabel parse(String text) {
    final lines = text.split(RegExp(r'[\r\n]+')).map((l) => _fixDigits(l.trim())).where((l) => l.isNotEmpty).toList();
    final best = <String, (double value, int score)>{};
    var energyAt = -1;

    void offer(String key, double value, int score) {
      final cur = best[key];
      if (cur == null || score > cur.$2) best[key] = (value, score);
    }

    for (var i = 0; i < lines.length; i++) {
      final line = lines[i];
      final key = _classify(line);
      if (key == null || key == 'skip') continue;
      final commas = ','.allMatches(line).length - RegExp(r'\d,\d').allMatches(line).length;
      final listy = commas >= 2 || line.length > 70; // an ingredient list, not a table row
      var score = (listy ? -4 : 0) + (energyAt >= 0 && i > energyAt ? 2 : 0);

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
      if (g == null && i + 1 < lines.length && _classify(lines[i + 1]) == null) {
        g = _grams(lines[i + 1]);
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
