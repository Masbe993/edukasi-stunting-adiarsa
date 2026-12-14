import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:provider/provider.dart';

import '../../core/theme.dart';
import '../../models/child_model.dart';
import '../../models/growth_record.dart';
import '../../providers/child_provider.dart';

class GrowthChartScreen extends StatelessWidget {
  final ChildModel child;

  const GrowthChartScreen({
    super.key,
    required this.child,
  });

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}';
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: Text('Grafik ${child.name}'),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Berat Badan'),
              Tab(text: 'Tinggi Badan'),
            ],
          ),
        ),
        body: FutureBuilder<List<GrowthRecord>>(
          future: context.read<ChildProvider>().records(child.childId),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }

            if (snapshot.hasError) {
              return Center(
                child: Text('Gagal memuat grafik: ${snapshot.error}'),
              );
            }

            final records = snapshot.data ?? [];

            if (records.isEmpty) {
              return _EmptyChartState(child: child);
            }

            // records dari provider descending, dibalik supaya grafik dari lama ke baru
            final sortedRecords = records.reversed.toList();

            return TabBarView(
              children: [
                _GrowthLineChart(
                  title: 'Grafik Berat Badan',
                  unit: 'kg',
                  records: sortedRecords,
                  valueGetter: (record) => record.weightKg,
                  dateLabel: _formatDate,
                ),
                _GrowthLineChart(
                  title: 'Grafik Tinggi Badan',
                  unit: 'cm',
                  records: sortedRecords,
                  valueGetter: (record) => record.heightCm,
                  dateLabel: _formatDate,
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _GrowthLineChart extends StatelessWidget {
  final String title;
  final String unit;
  final List<GrowthRecord> records;
  final double Function(GrowthRecord record) valueGetter;
  final String Function(DateTime date) dateLabel;

  const _GrowthLineChart({
    required this.title,
    required this.unit,
    required this.records,
    required this.valueGetter,
    required this.dateLabel,
  });

  @override
  Widget build(BuildContext context) {
    final values = records.map(valueGetter).toList();

    final minValue = values.reduce(math.min);
    final maxValue = values.reduce(math.max);

    final padding = unit == 'kg' ? 1.0 : 3.0;

    final minY = math.max(0.0, minValue - padding);
    final maxY = maxValue + padding;

    final spots = records.asMap().entries.map((entry) {
      final index = entry.key.toDouble();
      final value = valueGetter(entry.value);
      return FlSpot(index, value);
    }).toList();

    final maxX = records.length <= 1 ? 1.0 : (records.length - 1).toDouble();

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Card(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 18, 16, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Menampilkan riwayat $title anak berdasarkan data pengukuran.',
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppTheme.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 24),

                  SizedBox(
                    height: 280,
                    child: LineChart(
                      LineChartData(
                        minX: 0,
                        maxX: maxX,
                        minY: minY,
                        maxY: maxY,
                        gridData: FlGridData(
                          show: true,
                          drawVerticalLine: false,
                          horizontalInterval: ((maxY - minY) / 4).clamp(1, 20),
                          getDrawingHorizontalLine: (value) {
                            return FlLine(
                              color: Colors.grey.shade300,
                              strokeWidth: 1,
                            );
                          },
                        ),
                        borderData: FlBorderData(
                          show: true,
                          border: Border.all(
                            color: Colors.grey.shade300,
                          ),
                        ),
                        titlesData: FlTitlesData(
                          topTitles: const AxisTitles(
                            sideTitles: SideTitles(showTitles: false),
                          ),
                          rightTitles: const AxisTitles(
                            sideTitles: SideTitles(showTitles: false),
                          ),
                          leftTitles: AxisTitles(
                            sideTitles: SideTitles(
                              showTitles: true,
                              reservedSize: 42,
                              getTitlesWidget: (value, meta) {
                                return Text(
                                  value.toStringAsFixed(0),
                                  style: const TextStyle(fontSize: 10),
                                );
                              },
                            ),
                          ),
                          bottomTitles: AxisTitles(
                            sideTitles: SideTitles(
                              showTitles: true,
                              reservedSize: 32,
                              interval: 1,
                              getTitlesWidget: (value, meta) {
                                final index = value.toInt();

                                if (index < 0 || index >= records.length) {
                                  return const SizedBox.shrink();
                                }

                                // Biar label bawah tidak terlalu penuh
                                if (records.length > 5 && index % 2 != 0) {
                                  return const SizedBox.shrink();
                                }

                                return Padding(
                                  padding: const EdgeInsets.only(top: 8),
                                  child: Text(
                                    dateLabel(records[index].recordedAt),
                                    style: const TextStyle(fontSize: 10),
                                  ),
                                );
                              },
                            ),
                          ),
                        ),
                        lineBarsData: [
                          LineChartBarData(
                            spots: spots,
                            isCurved: true,
                            barWidth: 3,
                            color: AppTheme.primary,
                            belowBarData: BarAreaData(
                              show: true,
                              color: AppTheme.primary.withOpacity(0.12),
                            ),
                            dotData: FlDotData(
                              show: true,
                              getDotPainter: (spot, percent, barData, index) {
                                return FlDotCirclePainter(
                                  radius: 4,
                                  color: AppTheme.primary,
                                  strokeWidth: 2,
                                  strokeColor: Colors.white,
                                );
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 16),

                  _LatestRecordInfo(
                    unit: unit,
                    records: records,
                    valueGetter: valueGetter,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _LatestRecordInfo extends StatelessWidget {
  final String unit;
  final List<GrowthRecord> records;
  final double Function(GrowthRecord record) valueGetter;

  const _LatestRecordInfo({
    required this.unit,
    required this.records,
    required this.valueGetter,
  });

  @override
  Widget build(BuildContext context) {
    final first = valueGetter(records.first);
    final latest = valueGetter(records.last);
    final diff = latest - first;

    String statusText;
    Color statusColor;

    if (diff > 0) {
      statusText = 'Naik ${diff.toStringAsFixed(1)} $unit';
      statusColor = Colors.green;
    } else if (diff < 0) {
      statusText = 'Turun ${diff.abs().toStringAsFixed(1)} $unit';
      statusColor = Colors.orange;
    } else {
      statusText = 'Tidak berubah';
      statusColor = Colors.grey;
    }

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: statusColor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: statusColor.withOpacity(0.25),
        ),
      ),
      child: Row(
        children: [
          Icon(
            diff >= 0 ? Icons.trending_up : Icons.trending_down,
            color: statusColor,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'Perkembangan terakhir: $statusText',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: statusColor,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyChartState extends StatelessWidget {
  final ChildModel child;

  const _EmptyChartState({
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.show_chart,
              size: 72,
              color: Colors.grey.shade300,
            ),
            const SizedBox(height: 16),
            const Text(
              'Belum ada riwayat pertumbuhan',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Edit data berat badan atau tinggi badan ${child.name} untuk mulai membuat grafik pertumbuhan.',
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppTheme.textSecondary,
                fontSize: 13,
              ),
            ),
          ],
        ),
      ),
    );
  }
}