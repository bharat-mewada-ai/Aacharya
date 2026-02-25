import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/habit.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({Key? key}) : super(key: key);

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  String username = "User";
  Box<Habit>? habitBox;

  @override
  void initState() {
    super.initState();
    _loadUsername();
    _openHabitBox();
  }

  void _loadUsername() {
    final box = Hive.box('userBox');
    setState(() {
      username = box.get('username', defaultValue: "User");
    });
  }

  Future<void> _openHabitBox() async {
    habitBox = await Hive.openBox<Habit>('habits');
    setState(() {});
  }

  Map<String, int> _todayStats() {
    if (habitBox == null || habitBox!.isEmpty) return {"total": 0, "done": 0};
    final today = _getTodayName();
    int done = habitBox!.values
        .where((h) => h.dailyStatus[today] == true)
        .length;
    return {"total": habitBox!.length, "done": done};
  }

  double _weeklyProgress() {
    if (habitBox == null || habitBox!.isEmpty) return 0.0;
    final now = DateTime.now();
    final weekDays = List<String>.generate(7, (i) {
      final day = now.subtract(Duration(days: i));
      return ["Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat"][day.weekday % 7];
    });

    int totalDone = 0;
    int totalPossible = habitBox!.length * weekDays.length;

    for (var habit in habitBox!.values) {
      for (var day in weekDays) {
        if (habit.dailyStatus[day] == true) totalDone++;
      }
    }

    return totalDone / totalPossible;
  }

  String _todayMood() {
    final moods = [
      "Feeling great 😄",
      "A bit tired 😌",
      "Excited 🚀",
      "Chill vibe 😎",
      "Motivated 💪",
      "Relaxed 🛋️",
    ];
    final dayIndex = DateTime.now().dayOfYear % moods.length;
    return moods[dayIndex];
  }

  void _editUsername() async {
    TextEditingController controller = TextEditingController(text: username);
    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Edit Username"),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(hintText: "Enter new username"),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            onPressed: () {
              final box = Hive.box('userBox');
              box.put('username', controller.text);
              setState(() {
                username = controller.text;
              });
              Navigator.pop(context);
            },
            child: const Text("Save"),
          ),
        ],
      ),
    );
  }

  void _logout() async {
    final box = Hive.box('userBox');
    await box.clear();
    Navigator.of(context).pushReplacementNamed('/login');
  }

  @override
  Widget build(BuildContext context) {
    final stats = _todayStats();
    final weekly = _weeklyProgress();
    final mood = _todayMood();

    return Scaffold(
      backgroundColor: Colors.teal[50],
      appBar: AppBar(
        title: const Text("Profile"),
        backgroundColor: Colors.teal,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: _logout,
            tooltip: "Logout",
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            CircleAvatar(
              radius: 50,
              backgroundImage: AssetImage('assets/profile.jpg'),
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  username,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                  ),
                ),
                const SizedBox(width: 8),
                GestureDetector(
                  onTap: _editUsername,
                  child: Icon(Icons.edit, color: Colors.teal),
                ),
              ],
            ),
            const SizedBox(height: 6),
            const Text(
              "bharat@example.com",
              style: TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 20),

            _statsCard(
              "Today's Habits",
              "${stats['done']} / ${stats['total']} done",
              progress: stats['total'] == 0
                  ? 0
                  : stats['done']! / stats['total']!,
            ),
            const SizedBox(height: 12),
            _statsCard(
              "Weekly Progress",
              "Consistency: ${(weekly * 100).toStringAsFixed(0)}%",
              progress: weekly,
            ),
            const SizedBox(height: 12),
            _statsCard("Mood", mood, progress: 0.7),

            const SizedBox(height: 20),
            const Align(
              alignment: Alignment.centerLeft,
              child: Text(
                "Quick Actions",
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _quickAction(Icons.track_changes, "Add Habit"),
                _quickAction(Icons.chat, "AI Help"),
                _quickAction(Icons.bar_chart, "Reports"),
              ],
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _statsCard(String title, String subtitle, {double progress = 0}) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black26,
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: Colors.teal,
            radius: 28,
            child: Icon(
              title.contains("Habit")
                  ? Icons.track_changes
                  : title.contains("Mood")
                  ? Icons.mood
                  : Icons.bar_chart,
              color: Colors.white,
              size: 28,
            ),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  subtitle,
                  style: const TextStyle(fontSize: 14, color: Colors.grey),
                ),
                const SizedBox(height: 6),
                if (progress > 0)
                  TweenAnimationBuilder<double>(
                    tween: Tween(begin: 0, end: progress),
                    duration: const Duration(milliseconds: 800),
                    builder: (context, value, child) => LinearProgressIndicator(
                      value: value,
                      color: Colors.teal,
                      backgroundColor: Colors.grey[300],
                      minHeight: 6,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _quickAction(IconData icon, String label, {VoidCallback? onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          CircleAvatar(
            radius: 26,
            backgroundColor: Colors.teal[50],
            child: Icon(icon, color: Colors.teal),
          ),
          const SizedBox(height: 6),
          Text(label, style: const TextStyle(color: Colors.black87)),
        ],
      ),
    );
  }

  String _getTodayName() {
    final now = DateTime.now();
    return ["Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat"][now.weekday % 7];
  }
}

// --- DateTime Extension for dayOfYear ---
extension DateTimeExtension on DateTime {
  int get dayOfYear {
    final startOfYear = DateTime(year, 1, 1);
    return difference(startOfYear).inDays + 1;
  }
}
