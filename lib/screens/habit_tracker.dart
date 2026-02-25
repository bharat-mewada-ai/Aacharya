import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart'; // For date formatting
import '../models/habit.dart';

class HabitTrackerScreen extends StatefulWidget {
  const HabitTrackerScreen({super.key});

  @override
  State<HabitTrackerScreen> createState() => _HabitTrackerScreenState();
}

class _HabitTrackerScreenState extends State<HabitTrackerScreen> {
  Box<Habit>? habitBox;
  final TextEditingController _habitController = TextEditingController();
  DateTime selectedDate = DateTime.now(); // Current selected date

  @override
  void initState() {
    super.initState();
    _openBox();
    _startDailyUpdater(); // Auto-update selectedDate daily
  }

  Future<void> _openBox() async {
    habitBox = await Hive.openBox<Habit>('habits');
    setState(() {});
  }

  void _addHabit(String name) {
    if (habitBox == null) return;
    final habit = Habit(name: name);
    habitBox!.add(habit);
    _habitController.clear();
    setState(() {});
  }

  void _toggleHabit(Habit habit, DateTime date) {
    String key = DateFormat('yyyy-MM-dd').format(date);
    habit.dailyStatus[key] = !(habit.dailyStatus[key] ?? false);
    habit.save();
    setState(() {});
  }

  List<BarChartGroupData> _generateBarData() {
    if (habitBox == null || habitBox!.isEmpty) return [];

    // Last 7 days from selectedDate
    List<DateTime> last7Days = List.generate(
      7,
      (i) => selectedDate.subtract(Duration(days: 6 - i)),
    );

    List<BarChartGroupData> bars = [];

    for (int i = 0; i < last7Days.length; i++) {
      String key = DateFormat('yyyy-MM-dd').format(last7Days[i]);
      int completed = habitBox!.values
          .where((h) => h.dailyStatus[key] == true)
          .length;

      bars.add(
        BarChartGroupData(
          x: i,
          barRods: [
            BarChartRodData(
              toY: completed.toDouble(),
              color: Colors.teal,
              width: 18,
              borderRadius: BorderRadius.circular(6),
            ),
          ],
        ),
      );
    }

    return bars;
  }

  void _startDailyUpdater() {
    final now = DateTime.now();
    final tomorrow = DateTime(now.year, now.month, now.day + 1);
    final duration = tomorrow.difference(now);

    Future.delayed(duration, () {
      setState(() {
        selectedDate = DateTime.now();
      });
      _startDailyUpdater(); // schedule next day
    });
  }

  @override
  Widget build(BuildContext context) {
    if (habitBox == null) {
      return const Center(child: CircularProgressIndicator());
    }

    return Scaffold(
      appBar: AppBar(title: const Text("Habit Tracker")),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                /// Date Picker
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      DateFormat('EEEE, MMM d, yyyy').format(selectedDate),
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.calendar_today),
                      onPressed: () async {
                        DateTime? picked = await showDatePicker(
                          context: context,
                          initialDate: selectedDate,
                          firstDate: DateTime(2022),
                          lastDate: DateTime(2100),
                        );
                        if (picked != null) {
                          setState(() {
                            selectedDate = picked;
                          });
                        }
                      },
                    ),
                  ],
                ),

                const SizedBox(height: 16),

                /// Chart for last 7 days
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: const [
                      BoxShadow(
                        color: Colors.black12,
                        blurRadius: 6,
                        offset: Offset(0, 3),
                      ),
                    ],
                  ),
                  child: SizedBox(
                    height: 180,
                    child: BarChart(
                      BarChartData(
                        alignment: BarChartAlignment.spaceAround,
                        maxY: habitBox!.length > 0
                            ? habitBox!.length.toDouble()
                            : 1,
                        barGroups: _generateBarData(),
                        borderData: FlBorderData(show: false),
                        gridData: FlGridData(show: true),
                        titlesData: FlTitlesData(show: true),
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 18),

                /// Add Habit
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _habitController,
                        decoration: InputDecoration(
                          hintText: "Add new habit...",
                          filled: true,
                          fillColor: Colors.grey.shade100,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: BorderSide.none,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    CircleAvatar(
                      radius: 26,
                      backgroundColor: Colors.teal,
                      child: IconButton(
                        icon: const Icon(Icons.add, color: Colors.white),
                        onPressed: () {
                          if (_habitController.text.isNotEmpty) {
                            _addHabit(_habitController.text);
                          }
                        },
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 18),

                /// Habit List
                Expanded(
                  child: ListView.builder(
                    itemCount: habitBox!.length,
                    itemBuilder: (context, index) {
                      final habit = habitBox!.getAt(index)!;

                      String key = DateFormat(
                        'yyyy-MM-dd',
                      ).format(selectedDate);
                      bool done = habit.dailyStatus[key] ?? false;

                      int completedDays = habit.dailyStatus.values
                          .where((v) => v == true)
                          .length;
                      double progress = completedDays / 7;

                      return Container(
                        margin: const EdgeInsets.symmetric(vertical: 6),
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: const [
                            BoxShadow(
                              color: Colors.black12,
                              blurRadius: 4,
                              offset: Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            /// Habit Name + %
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  habit.name,
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                Text("${(progress * 100).toInt()}%"),
                              ],
                            ),

                            const SizedBox(height: 8),

                            /// Progress bar
                            LinearProgressIndicator(
                              value: progress,
                              minHeight: 8,
                              borderRadius: BorderRadius.circular(10),
                            ),

                            const SizedBox(height: 10),

                            /// Toggle for selected date
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                GestureDetector(
                                  onTap: () =>
                                      _toggleHabit(habit, selectedDate),
                                  child: CircleAvatar(
                                    radius: 18,
                                    backgroundColor: done
                                        ? Colors.green
                                        : Colors.grey.shade300,
                                    child: done
                                        ? const Icon(
                                            Icons.check,
                                            color: Colors.white,
                                          )
                                        : const Icon(
                                            Icons.close,
                                            color: Colors.white,
                                          ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
