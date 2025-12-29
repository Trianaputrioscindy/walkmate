import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';

class LaporanPage extends StatelessWidget {
  final String steps;

  const LaporanPage({super.key, required this.steps});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Laporan',
              style: TextStyle(
                  fontWeight: FontWeight.bold, color: Colors.white)),
          backgroundColor: const Color(0xFF2196F3),
          foregroundColor: Colors.white,
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Mingguan'),
              Tab(text: 'Bulanan'),
            ],
            indicatorColor: Colors.white,
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white70,
            labelStyle: TextStyle(fontWeight: FontWeight.bold),
          ),
        ),
        body: TabBarView(
          children: [
            WeeklyReport(steps: steps),
            MonthlyReport(steps: steps),
          ],
        ),
      ),
    );
  }
}

class WeeklyReport extends StatelessWidget {
  final String steps;
  const WeeklyReport({super.key, required this.steps});

  List<FlSpot> _getWeeklySpots(int currentSteps) {
    final today = DateTime.now();
    int todayIndex = today.weekday - 1;

    List<FlSpot> spots =
        List.generate(7, (index) => FlSpot(index.toDouble(), 0));

    if (todayIndex >= 0 && todayIndex < 7) {
      spots[todayIndex] =
          FlSpot(todayIndex.toDouble(), currentSteps.toDouble());
    }

    return spots;
  }

  @override
  Widget build(BuildContext context) {
    int currentSteps = int.tryParse(steps) ?? 0;
    List<FlSpot> spots = _getWeeklySpots(currentSteps);

    double totalSteps = spots.fold(0, (prev, element) => prev + element.y);
    double totalCalories = totalSteps * 0.04;

    return ListView(
      padding: const EdgeInsets.all(16.0),
      children: <Widget>[
        Text(
          'Laporan Mingguan',
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
                color: Colors.deepPurple,
              ),
        ),
        const SizedBox(height: 20),
        SizedBox(
          height: 200,
          child: LineChart(
            LineChartData(
              gridData: const FlGridData(show: false),
              titlesData: FlTitlesData(
                leftTitles:
                    const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                topTitles:
                    const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                rightTitles:
                    const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                bottomTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 30,
                    getTitlesWidget: (value, meta) {
                      const days = [
                        'Sen',
                        'Sel',
                        'Rab',
                        'Kam',
                        'Jum',
                        'Sab',
                        'Min'
                      ];
                      if (value.toInt() >= 0 && value.toInt() < days.length) {
                        return SideTitleWidget(
                          axisSide: meta.axisSide,
                          child: Text(days[value.toInt()],
                              style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Colors.black54)),
                        );
                      }
                      return const Text('');
                    },
                    interval: 1,
                  ),
                ),
              ),
              borderData: FlBorderData(
                show: true,
                border: Border.all(color: Colors.grey.shade300, width: 1),
              ),
              minX: 0,
              maxX: 6,
              minY: 0,
              lineBarsData: [
                LineChartBarData(
                  spots: spots,
                  isCurved: true,
                  barWidth: 4,
                  isStrokeCapRound: true,
                  dotData: const FlDotData(show: false),
                  belowBarData: BarAreaData(
                    show: true,
                    color: const Color(0xFF2196F3).withAlpha(50),
                  ),
                  color: const Color(0xFF2196F3),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 24),
        ListTile(
          leading: const Icon(Icons.directions_walk, color: Colors.deepPurple),
          title: Text('Total Langkah',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
          subtitle: Text('${totalSteps.toStringAsFixed(0)} langkah'),
        ),
        ListTile(
          leading:
              const Icon(Icons.local_fire_department, color: Colors.redAccent),
          title: Text('Total Kalori Terbakar',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
          subtitle: Text('${totalCalories.toStringAsFixed(2)} kkal'),
        ),
      ],
    );
  }
}

class MonthlyReport extends StatelessWidget {
  final String steps;
  const MonthlyReport({super.key, required this.steps});

  List<BarChartGroupData> _getMonthlyBars(int currentDaySteps) {
    final today = DateTime.now();
    int weekOfMonthIndex = ((today.day - 1) / 7).floor();

    List<BarChartGroupData> bars = [];
    for (int i = 0; i < 4; i++) {
      double stepsForWeek =
          (i == weekOfMonthIndex) ? currentDaySteps.toDouble() : 0;
      bars.add(BarChartGroupData(x: i, barRods: [
        BarChartRodData(
            toY: stepsForWeek, color: const Color(0xFF2196F3), width: 16)
      ]));
    }
    return bars;
  }

  @override
  Widget build(BuildContext context) {
    int currentSteps = int.tryParse(steps) ?? 0;
    List<BarChartGroupData> bars = _getMonthlyBars(currentSteps);

    double totalSteps =
        bars.fold(0, (prev, element) => prev + element.barRods.first.toY);
    double totalCalories = totalSteps * 0.04;

    return ListView(
      padding: const EdgeInsets.all(16.0),
      children: <Widget>[
        Text(
          'Laporan Bulanan',
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.bold,
            color: Colors.deepPurple,
          ),
        ),
        const SizedBox(height: 20),
        SizedBox(
          height: 200,
          child: BarChart(
            BarChartData(
              alignment: BarChartAlignment.spaceAround,
              barTouchData: BarTouchData(enabled: false),
              titlesData: FlTitlesData(
                leftTitles:
                    const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                topTitles:
                    const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                rightTitles:
                    const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                bottomTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 30,
                    getTitlesWidget: (double value, TitleMeta meta) {
                      const weeks = ['Mg1', 'Mg2', 'Mg3', 'Mg4'];
                      if (value.toInt() >= 0 && value.toInt() < weeks.length) {
                        return SideTitleWidget(
                          axisSide: meta.axisSide,
                          child: Text(weeks[value.toInt()],
                              style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Colors.black54)),
                        );
                      }
                      return const Text('');
                    },
                    interval: 1,
                  ),
                ),
              ),
              borderData: FlBorderData(show: false),
              barGroups: bars,
              gridData: const FlGridData(show: false),
            ),
          ),
        ),
        const SizedBox(height: 24),
        ListTile(
          leading: const Icon(Icons.directions_walk, color: Colors.deepPurple),
          title: Text('Total Langkah',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
          subtitle: Text('${totalSteps.toStringAsFixed(0)} langkah'),
        ),
        ListTile(
          leading:
              const Icon(Icons.local_fire_department, color: Colors.redAccent),
          title: Text('Total Kalori Terbakar',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
          subtitle: Text('${totalCalories.toStringAsFixed(2)} kkal'),
        ),
      ],
    );
  }
}
