import 'package:flutter/material.dart';

import '../../../core/utils/currency_formatter.dart';
import '../../subscriptions/data/transaction_repository.dart';
import '../../subscriptions/models/transaction_record.dart';
import '../../subscriptions/domain/notification_parser.dart';
import '../widgets/subscription_pie_chart.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});
  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  final _repository = TransactionRepository();
  DateTime _month = DateTime(DateTime.now().year, DateTime.now().month);
  late Future<List<TransactionRecord>> _future;

  @override
  void initState() {
    super.initState();
    _reload();
  }

  void _reload() {
    _future = _repository.getForMonth(_month);
  }

  Future<void> _addRecord() async {
    final nameController = TextEditingController();
    final amountController = TextEditingController();
    final saved = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Catat pembayaran'),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          TextField(
              controller: nameController,
              decoration: const InputDecoration(labelText: 'Nama langganan')),
          TextField(
              controller: amountController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                  labelText: 'Jumlah', prefixText: 'Rp ')),
        ]),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Batal')),
          FilledButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Simpan')),
        ],
      ),
    );
    final amount =
        int.tryParse(amountController.text.replaceAll('.', '').trim());
    if (saved == true &&
        amount != null &&
        amount > 0 &&
        nameController.text.trim().isNotEmpty) {
      final lastDay = DateUtils.getDaysInMonth(_month.year, _month.month);
      final day = DateTime.now().day > lastDay ? lastDay : DateTime.now().day;
      await _repository.insert(TransactionRecord(
        amount: amount,
        merchantName: nameController.text.trim(),
        transactionDate: DateTime(
          _month.year,
          _month.month,
          day,
        ),
        source: TransactionSource.manual,
      ));
      if (mounted) setState(_reload);
    }
    nameController.dispose();
    amountController.dispose();
  }

  Future<void> _simulateNotification() async {
    final textController = TextEditingController(
      text: 'Pembayaran berhasil ke Netflix sebesar Rp 54.000',
    );
    final saved = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Simulasi notifikasi'),
        content: TextField(
          controller: textController,
          maxLines: 4,
          decoration: const InputDecoration(
            labelText: 'Teks notifikasi',
            hintText: 'Contoh: Pembayaran berhasil ke Netflix Rp 54.000',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Impor'),
          ),
        ],
      ),
    );
    if (saved == true) {
      final parsed = NotificationParser.parse(textController.text);
      if (parsed != null) {
        await _repository.insert(TransactionRecord(
          amount: parsed.amount,
          merchantName: parsed.merchantName,
          transactionDate: DateTime.now(),
          source: TransactionSource.notification,
        ));
        if (mounted) setState(_reload);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Notifikasi berhasil diparsing.')),
          );
        }
      } else if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Nominal atau teks notifikasi tidak dikenali.'),
          ),
        );
      }
    }
    textController.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Riwayat bulanan')),
        body: FutureBuilder<List<TransactionRecord>>(
          future: _future,
          builder: (context, snapshot) {
            if (!snapshot.hasData)
              return const Center(child: CircularProgressIndicator());
            final records = snapshot.data!;
            final total =
                records.fold<int>(0, (sum, record) => sum + record.amount);
            final slices = <String, int>{};
            for (final record in records) {
              final name = record.merchantName ?? 'Langganan';
              slices[name] = (slices[name] ?? 0) + record.amount;
            }
            return ListView(padding: const EdgeInsets.all(16), children: [
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                IconButton(
                    onPressed: () => setState(() {
                          _month = DateTime(_month.year, _month.month - 1);
                          _reload();
                        }),
                    icon: const Icon(Icons.chevron_left)),
                Text('${_month.month}/${_month.year}',
                    style: Theme.of(context).textTheme.titleLarge),
                IconButton(
                    onPressed: () => setState(() {
                          _month = DateTime(_month.year, _month.month + 1);
                          _reload();
                        }),
                    icon: const Icon(Icons.chevron_right)),
              ]),
              Card(
                  child: ListTile(
                      title: const Text('Total pembayaran'),
                      trailing: Text(formatIdr(total),
                          style: Theme.of(context).textTheme.titleMedium))),
              const SizedBox(height: 12),
              if (records.isNotEmpty)
                SubscriptionPieChart.slices(
                  slices: slices.entries
                      .map((entry) =>
                          CostSlice(name: entry.key, amount: entry.value))
                      .toList(),
                ),
              if (records.isNotEmpty) const SizedBox(height: 12),
              if (records.isEmpty)
                const Card(
                    child: Padding(
                        padding: EdgeInsets.all(20),
                        child: Text(
                            'Belum ada pembayaran yang tercatat pada bulan ini.')))
              else
                ...records.map((record) => Card(
                    child: ListTile(
                        title: Text(record.merchantName ?? 'Langganan'),
                        subtitle: Text(
                            '${record.transactionDate.day}/${record.transactionDate.month}/${record.transactionDate.year}'),
                        trailing: Text(formatIdr(record.amount))))),
            ]);
          },
        ),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: _showAddMenu,
          icon: const Icon(Icons.add),
          label: const Text('Tambah'),
        ),
      );

  Future<void> _showAddMenu() async {
    final action = await showModalBottomSheet<String>(
      context: context,
      builder: (sheetContext) => SafeArea(
        child: Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.edit_outlined),
              title: const Text('Catat pembayaran manual'),
              onTap: () => Navigator.pop(sheetContext, 'manual'),
            ),
            ListTile(
              leading: const Icon(Icons.notifications_active_outlined),
              title: const Text('Simulasi notifikasi transaksi'),
              onTap: () => Navigator.pop(sheetContext, 'notification'),
            ),
          ],
        ),
      ),
    );
    if (action == 'manual') {
      await _addRecord();
    } else if (action == 'notification') {
      await _simulateNotification();
    }
  }
}
