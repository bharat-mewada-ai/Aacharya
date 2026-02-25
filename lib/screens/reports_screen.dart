import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import '../models/habit.dart';

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  Box<Habit>? habitBox;
  Box? memoBox;

  @override
  void initState() {
    super.initState();
    _openBoxes();
  }

  Future<void> _openBoxes() async {
    habitBox = await Hive.openBox<Habit>('habits');
    memoBox = await Hive.openBox('memos');
    setState(() {});
  }

  /// --- LAST 7 DATES ---
  List<DateTime> _getLast7Dates() {
    final now = DateTime.now();
    return List.generate(7, (i) => now.subtract(Duration(days: 6 - i)));
  }

  /// --- X-Axis LABELS ---
  List<String> _getDateLabels() {
    return _getLast7Dates()
        .map((d) => DateFormat('dd MMM').format(d)) // e.g., 11 Feb
        .toList();
  }

  /// --- WEEKLY HABIT DATA ---
  List<FlSpot> getWeeklyHabitSpots() {
    if (habitBox == null || habitBox!.isEmpty) return [];

    final last7Dates = _getLast7Dates();
    List<FlSpot> spots = [];

    for (int i = 0; i < last7Dates.length; i++) {
      String key = DateFormat('yyyy-MM-dd').format(last7Dates[i]);
      int doneCount = habitBox!.values
          .where((h) => h.dailyStatus[key] == true)
          .length;
      spots.add(FlSpot(i.toDouble(), doneCount.toDouble()));
    }

    return spots;
  }

  /// --- CONSISTENCY ---
  double getConsistency() {
    if (habitBox == null || habitBox!.isEmpty) return 0.0;
    final last7Dates = _getLast7Dates();
    int totalPossible = habitBox!.length * last7Dates.length;
    int totalDone = 0;

    for (var habit in habitBox!.values) {
      for (var date in last7Dates) {
        String key = DateFormat('yyyy-MM-dd').format(date);
        if (habit.dailyStatus[key] == true) totalDone++;
      }
    }
    return totalDone / totalPossible;
  }

  /// --- MOOD SUMMARY ---
  Map<String, int> getMoodSummary() {
    if (memoBox == null || memoBox!.isEmpty) return {};
    final now = DateTime.now();
    final weekAgo = now.subtract(const Duration(days: 6));
    Map<String, int> summary = {};

    for (var memo in memoBox!.values) {
      final date = DateTime.parse(memo['date']);
      if (date.isBefore(weekAgo)) continue;
      String mood = memo['detectedMood'] ?? 'Neutral';
      summary[mood] = (summary[mood] ?? 0) + 1;
    }
    return summary;
  }

  /// --- SUMMARY CARD ---
  Widget _summaryCard() {
    final moodSummary = getMoodSummary();
    final consistency = getConsistency();

    String dominantMood = "Neutral";
    int maxCount = 0;
    moodSummary.forEach((k, v) {
      if (v > maxCount) {
        dominantMood = k;
        maxCount = v;
      }
    });

    String recommendation = "Keep it up!";
    if (["Sad", "Angry", "Tired"].contains(dominantMood)) {
      recommendation = "Consider relaxing activities and rest.";
    } else if (["Happy", "Excited", "Loved"].contains(dominantMood)) {
      recommendation = "Great mood! Keep the momentum.";
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.teal[50],
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Weekly Summary",
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),
          Text("Consistency: ${(consistency * 100).toStringAsFixed(0)}%"),
          Text("Dominant Mood: $dominantMood"),
          const SizedBox(height: 6),
          Text("Recommendation: $recommendation"),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final spots = getWeeklyHabitSpots();
    final dateLabels = _getDateLabels();
    final moodSummary = getMoodSummary();

    return Scaffold(
      appBar: AppBar(title: const Text('Reports'), centerTitle: true),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _summaryCard(),
              const SizedBox(height: 20),

              const Text(
                "Weekly Habit Completion",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),
              if (spots.isEmpty) const Text("No habit data available."),
              if (spots.isNotEmpty)
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: SizedBox(
                    width: dateLabels.length * 60, // enough width for labels
                    height: 200,
                    child: LineChart(
                      LineChartData(
                        minY: 0,
                        maxY:
                            habitBox!.values
                                .map(
                                  (h) => h.dailyStatus.values
                                      .where((v) => v)
                                      .length,
                                )
                                .fold<int>(
                                  0,
                                  (prev, curr) => curr > prev ? curr : prev,
                                )
                                .toDouble() +
                            1,
                        lineBarsData: [
                          LineChartBarData(
                            spots: spots,
                            isCurved: true,
                            color: Colors.teal,
                            barWidth: 3,
                            dotData: FlDotData(show: true),
                          ),
                        ],
                        titlesData: FlTitlesData(
                          leftTitles: AxisTitles(
                            sideTitles: SideTitles(showTitles: true),
                          ),
                          bottomTitles: AxisTitles(
                            sideTitles: SideTitles(
                              showTitles: true,
                              reservedSize: 40,
                              getTitlesWidget: (value, meta) {
                                int idx = value.toInt();
                                if (idx < 0 || idx >= dateLabels.length)
                                  return const Text('');
                                return Transform.rotate(
                                  angle: -0.5, // tilt labels ~-28 deg
                                  child: Text(
                                    dateLabels[idx],
                                    style: const TextStyle(fontSize: 12),
                                  ),
                                );
                              },
                            ),
                          ),
                        ),
                        gridData: FlGridData(show: true),
                        borderData: FlBorderData(show: true),
                      ),
                    ),
                  ),
                ),
              const SizedBox(height: 20),

              const Text(
                "Mood Summary (Last 7 Days)",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),
              if (moodSummary.isEmpty) const Text("No mood data available."),
              ...moodSummary.entries.map(
                (e) => ListTile(
                  leading: const Icon(Icons.mood, color: Colors.teal),
                  title: Text(e.key),
                  trailing: Text("${e.value} times"),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
