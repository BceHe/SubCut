import 'package:flutter_test/flutter_test.dart';
import 'package:subcut/features/subscriptions/domain/notification_parser.dart';

void main() {
  test('parses Indonesian subscription transaction notifications', () {
    final result = NotificationParser.parse(
      'Pembayaran berhasil ke Netflix sebesar Rp 54.000',
    );

    expect(result?.merchantName, 'Netflix');
    expect(result?.amount, 54000);
  });

  test('parses IDR format and rejects notifications without a valid amount',
      () {
    final result = NotificationParser.parse(
      'IDR 1.250.000 transaksi berhasil di Spotify',
    );

    expect(result?.merchantName, 'Spotify');
    expect(result?.amount, 1250000);
    expect(NotificationParser.parse('Pembayaran berhasil'), isNull);
  });
}
