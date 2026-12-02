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

/// Parses OCR text of a nutrition facts table (EU "per 100 g" and US style,
/// English and a few common EU languages).
///
/// On-device OCR is the PoC approach. For production, sending the photo to a
/// vision-capable LLM that returns structured JSON copes much better with
/// multi-column tables and other languages; keep this parser as an offline
/// fallback.
class NutritionLabelParser {
  static final _number = RegExp(r'(\d+(?:[.,]\d+)?)');
  static final _kcal = RegExp(r'(\d+(?:[.,]\d+)?)\s*kcal', caseSensitive: false);
  static final _kj = RegExp(r'(\d+(?:[.,]\d+)?)\s*kj', caseSensitive: false);

  // Order matters: "of which sugars" must win over "carbohydrate",
  // "saturates" over "fat".
  static const _keywords = <String, List<String>>{
    'skip': ['saturat', 'gesättigt', 'satur', 'trans', 'mono', 'poly', 'salt', 'sodium', 'salz', 'sel '],
    'sugar': ['sugar', 'zucker', 'sucre', 'zucch', 'azúcar', 'azucar'],
    'fiber': ['fibre', 'fiber', 'ballaststoff', 'fibra', 'fibres'],
    'protein': ['protein', 'eiweiß', 'eiweiss', 'protéine', 'proteine', 'proteína'],
    'carbs': ['carbohydrate', 'carb', 'kohlenhydrat', 'glucides', 'carboidrati', 'hidratos'],
    'fat': ['fat', 'fett', 'matières grasses', 'grassi', 'grasas', 'lipid'],
    'kcal': ['energy', 'calories', 'energie', 'énergie', 'energia', 'kcal'],
  };

  static double _toDouble(String s) => double.parse(s.replaceAll(',', '.'));

  static String? _classify(String line) {
    final l = line.toLowerCase();
    for (final entry in _keywords.entries) {
      if (entry.value.any(l.contains)) return entry.key;
    }
    return null;
  }

  static ParsedLabel parse(String text) {
    final lines = text.split(RegExp(r'[\r\n]+')).map((l) => l.trim()).where((l) => l.isNotEmpty).toList();
    final values = <String, double>{};

    for (var i = 0; i < lines.length; i++) {
      final line = lines[i];
      final key = _classify(line);
      if (key == null || key == 'skip' || values.containsKey(key)) continue;

      if (key == 'kcal') {
        final kcal = _kcal.firstMatch(line) ?? (i + 1 < lines.length ? _kcal.firstMatch(lines[i + 1]) : null);
        if (kcal != null) {
          values['kcal'] = _toDouble(kcal.group(1)!);
          continue;
        }
        final kj = _kj.firstMatch(line);
        if (kj != null) {
          values['kcal'] = (_toDouble(kj.group(1)!) / 4.184).roundToDouble();
          continue;
        }
        // US style: "Calories 250"
        final n = _number.firstMatch(line);
        if (n != null && line.toLowerCase().contains('calories')) {
          values['kcal'] = _toDouble(n.group(1)!);
        }
        continue;
      }

      // Value on the same line, otherwise on the next line (OCR often
      // splits label and value).
      var match = _number.firstMatch(line);
      if (match == null && i + 1 < lines.length && _classify(lines[i + 1]) == null) {
        match = _number.firstMatch(lines[i + 1]);
      }
      if (match != null) values[key] = _toDouble(match.group(1)!);
    }

    return ParsedLabel(
      kcal: values['kcal'],
      protein: values['protein'],
      fat: values['fat'],
      carbs: values['carbs'],
      sugar: values['sugar'],
      fiber: values['fiber'],
    );
  }
}
