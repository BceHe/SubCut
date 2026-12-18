import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../core/utils/currency_formatter.dart';
import '../../subscriptions/models/subscription.dart';

class CostSlice {
  const CostSlice({required this.name, required this.amount});
  final String name;
  final int amount;
}

class SubscriptionPieChart extends StatelessWidget {
  const SubscriptionPieChart({required this.subscriptions, super.key})
      : slices = null;

  const SubscriptionPieChart.slices({required this.slices, super.key})
      : subscriptions = null;

  final List<Subscription>? subscriptions;
  final List<CostSlice>? slices;

  @override
  Widget build(BuildContext context) {
    final chartSlices = (slices ??
            subscriptions!
                .map((item) => CostSlice(
                      name: item.name,
                      amount: item.monthlyCost.round(),
                    ))
                .toList())
        .where((item) => item.amount > 0)
        .toList();
    if (chartSlices.isEmpty) {
      return const Card(
          child: Padding(
              padding: EdgeInsets.all(20),
              child: Text('Belum ada data untuk grafik.')));
    }
    final total = chartSlices.fold<int>(0, (sum, item) => sum + item.amount);
    final colors = _colors(context, chartSlices.length);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(
            slices == null
                ? 'Biaya per langganan'
                : 'Riwayat biaya per langganan',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            height: 190,
            child: CustomPaint(
              painter: _PiePainter(
                values:
                    chartSlices.map((item) => item.amount.toDouble()).toList(),
                colors: colors,
              ),
            ),
          ),
          const SizedBox(height: 12),
          ...chartSlices.asMap().entries.map((entry) {
            final item = entry.value;
            final color = colors[entry.key];
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 3),
              child: Row(children: [
                Container(
                    width: 12,
                    height: 12,
                    decoration:
                        BoxDecoration(color: color, shape: BoxShape.circle)),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    item.name,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Text(
                    '${formatIdr(item.amount)} (${(item.amount / total * 100).toStringAsFixed(0)}%)'),
              ]),
            );
          }),
        ]),
      ),
    );
  }

  List<Color> _colors(BuildContext context, int count) {
    final base = [
      Theme.of(context).colorScheme.primary,
      Colors.orange,
      Colors.green,
      Colors.purple,
      Colors.red,
      Colors.teal
    ];
    return List.generate(count, (index) => base[index % base.length]);
  }
}

class _PiePainter extends CustomPainter {
  _PiePainter({required this.values, required this.colors});
  final List<double> values;
  final List<Color> colors;

  @override
  void paint(Canvas canvas, Size size) {
    final total = values.fold<double>(0, (sum, value) => sum + value);
    final diameter = math.min(size.width, size.height);
    final rect =
        Rect.fromCircle(center: size.center(Offset.zero), radius: diameter / 2);
    var start = -math.pi / 2;
    for (var i = 0; i < values.length; i++) {
      final sweep = values[i] / total * math.pi * 2;
      canvas.drawArc(rect, start, sweep, true, Paint()..color = colors[i]);
      start += sweep;
    }
  }

  @override
  bool shouldRepaint(covariant _PiePainter oldDelegate) =>
      oldDelegate.values != values;
}
