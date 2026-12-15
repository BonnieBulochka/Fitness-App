/// Product numbers (EAN-8, UPC-A, EAN-13, GTIN-14) in scanned codes.
library;

bool _valid(String digits) {
  if (!const {8, 12, 13, 14}.contains(digits.length)) return false;
  var sum = 0;
  for (var i = 0; i < digits.length - 1; i++) {
    final fromRight = digits.length - 2 - i;
    sum += int.parse(digits[i]) * (fromRight.isEven ? 3 : 1);
  }
  return (10 - sum % 10) % 10 == int.parse(digits[digits.length - 1]);
}

/// One spelling per product: 13 digits (UPC-A gets a leading 0, a GTIN-14
/// loses its 0), EAN-8 stays 8 digits.
String _normal(String gtin) => switch (gtin.length) {
  12 => '0$gtin',
  14 when gtin.startsWith('000000') => gtin.substring(6),
  14 when gtin.startsWith('0') => gtin.substring(1),
  _ => gtin,
};

/// The short US code (UPC-E, 0 or 1 + 6 digits + check digit) written out.
String? _fromUpcE(String c) {
  if (c[0] != '0' && c[0] != '1') return null;
  final d = c.substring(1, 7), last = d[5];
  final body = switch (last) {
    '0' || '1' || '2' => '${d.substring(0, 2)}${last}0000${d.substring(2, 5)}',
    '3' => '${d.substring(0, 3)}00000${d.substring(3, 5)}',
    '4' => '${d.substring(0, 4)}00000${d[4]}',
    _ => '${d.substring(0, 5)}0000$last',
  };
  return '${c[0]}$body${c[7]}';
}

/// The product number in a scanned (or typed) code, or null if there is
/// none. Understands plain barcodes, the square "Честный знак" Data Matrix
/// codes on Russian products (GS1: 01 + 14 digits + serial number) and GS1
/// web links in QR codes.
String? productNumber(String raw) {
  // GS1 separators and the symbology prefix some scanners add.
  final code = raw.replaceAll(RegExp(r'^\](?:d2|Q3|C1|e0)'), '').replaceAll(RegExp(r'^[\x1d\xe8]+'), '').trim();
  final plain = code.replaceAll(RegExp(r'[\s-]'), '');
  if (RegExp(r'^\d+$').hasMatch(plain)) {
    if (_valid(plain)) return _normal(plain);
    final long = plain.length == 8 ? _fromUpcE(plain) : null;
    if (long != null && _valid(long)) return _normal(long);
  }
  final gs1 =
      RegExp(r'^\(?01\)?(\d{14})').firstMatch(code) ?? // Data Matrix
      RegExp(r'^https?://\S*/01/(\d{14})\b').firstMatch(code) ?? // GS1 Digital Link
      RegExp(r'^(\d{14})\D').firstMatch(code); // short Честный знак code: GTIN + serial
  final gtin = gs1?.group(1);
  return gtin != null && _valid(gtin) ? _normal(gtin) : null;
}
