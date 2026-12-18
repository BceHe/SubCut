import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:subcut/core/services/ocr_service.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('recognizes invoice text on device', (tester) async {
    final service = OcrService();
    final tempDirectory = await Directory.systemTemp.createTemp('subcut-ocr-');
    addTearDown(() async {
      await service.dispose();
      await tempDirectory.delete(recursive: true);
    });

    final image = await rootBundle.load(
      'integration_test/assets/invoice_sample.png',
    );
    final imagePath =
        '${tempDirectory.path}${Platform.pathSeparator}invoice_sample.png';
    await File(imagePath).writeAsBytes(
      image.buffer.asUint8List(image.offsetInBytes, image.lengthInBytes),
    );

    final text = await service.recognizeText(imagePath);
    expect(text.toUpperCase(), contains('NETFLIX'));
    expect(text.replaceAll(RegExp(r'[^0-9]'), ''), contains('54000'));
  });
}
