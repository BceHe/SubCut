class NotificationTransaction {
  const NotificationTransaction({
    required this.merchantName,
    required this.amount,
  });

  final String merchantName;
  final int amount;
}

class NotificationParser {
  const NotificationParser._();

  static NotificationTransaction? parse(String rawText) {
    final text = rawText.replaceAll(RegExp(r'\r\n?'), '\n').trim();
    if (text.isEmpty) {
      return null;
    }

    final amountMatch = RegExp(
      r'(?:Rp\.?|IDR)\s*([0-9][0-9.,]*)',
      caseSensitive: false,
    ).firstMatch(text);
    if (amountMatch == null) {
      return null;
    }

    final amount = int.tryParse(
      amountMatch.group(1)!.replaceAll('.', '').replaceAll(',', ''),
    );
    if (amount == null || amount <= 0) {
      return null;
    }

    var merchant = 'Langganan';
    final merchantMatch = RegExp(
      r'(?:ke|di|merchant|dari)\s+([A-Za-z0-9][A-Za-z0-9 ._-]{1,40})',
      caseSensitive: false,
    ).firstMatch(text);
    if (merchantMatch != null) {
      merchant = merchantMatch
          .group(1)!
          .split(RegExp(r'\b(?:sebesar|senilai|nominal|tanggal)\b',
              caseSensitive: false))
          .first
          .trim()
          .replaceAll(RegExp(r'[.,;:]$'), '')
          .trim();
    } else {
      final line = text.split('\n').map((value) => value.trim()).firstWhere(
            (value) =>
                value.isNotEmpty &&
                !RegExp(r'(?:Rp\.?|IDR|\b(?:berhasil|pembayaran|transaksi)\b)',
                        caseSensitive: false)
                    .hasMatch(value),
            orElse: () => '',
          );
      if (line.isNotEmpty) {
        merchant = line;
      }
    }

    if (merchant.isEmpty) {
      merchant = 'Langganan';
    }
    return NotificationTransaction(merchantName: merchant, amount: amount);
  }
}
