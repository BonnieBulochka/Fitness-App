import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';

import 'label_parser.dart';

/// Reads a nutrition label photo with on-device ML Kit OCR.
class LabelScanner {
  Future<ParsedLabel> scanImage(String imagePath) async {
    final recognizer = TextRecognizer(script: TextRecognitionScript.latin);
    try {
      final result = await recognizer.processImage(InputImage.fromFilePath(imagePath));
      return NutritionLabelParser.parse(result.text);
    } finally {
      await recognizer.close();
    }
  }
}
