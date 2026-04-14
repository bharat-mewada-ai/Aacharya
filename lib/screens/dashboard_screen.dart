import 'package:flutter/material.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Aacharya"), centerTitle: true),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            /// Greeting
            const Text(
              "Good Evening",
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 16),

            /// Consistency Score Card
            Card(
              elevation: 4,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: const [
                    Text("Consistency Score", style: TextStyle(fontSize: 16)),
                    SizedBox(height: 10),
                    Text(
                      "76 / 100",
                      style: TextStyle(
                        fontSize: 36,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 8),
                    Text("Rank: #8 / 30"),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 20),

            /// Today's Missions
            const Text(
              "Today's Missions",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 10),

            missionTile("Drink Water Goal", true),
            missionTile("Complete Workout", false),
            missionTile("Sleep Before 11:30", false),
            missionTile("Finish Habits", false),

            const SizedBox(height: 20),

            /// Streak Card
            Card(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: const ListTile(
                leading: Icon(
                  Icons.local_fire_department,
                  color: Colors.orange,
                ),
                title: Text("12 Day Streak"),
                subtitle: Text("Keep going!"),
              ),
            ),

            const SizedBox(height: 20),

            /// Quick Actions
            const Text(
              "Quick Actions",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 10),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                quickButton(Icons.add, "Habit"),
                quickButton(Icons.mood, "Mood"),
                quickButton(Icons.directions_walk, "Activity"),
                quickButton(Icons.water_drop, "Water"),
              ],
            ),

            const SizedBox(height: 20),

            /// League Preview
            const Text(
              "League Snapshot",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),

            Card(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                children: const [
                  ListTile(title: Text("1. Rahul - 92")),
                  ListTile(title: Text("2. Anya - 89")),
                  ListTile(title: Text("3. Vikram - 85")),
                  ListTile(title: Text("8. You - 76")),
                ],
              ),
            ),

            const SizedBox(height: 20),

            /// Mentor Tip
            Card(
              color: Colors.green.shade50,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: const ListTile(
                leading: Icon(Icons.lightbulb, color: Colors.green),
                title: Text("Mentor Tip"),
                subtitle: Text("Sleep earlier today to gain extra points."),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Mission Tile Widget
  static Widget missionTile(String title, bool done) {
    return Card(
      child: ListTile(
        leading: Icon(
          done ? Icons.check_circle : Icons.radio_button_unchecked,
          color: done ? Colors.green : Colors.grey,
        ),
        title: Text(title),
      ),
    );
  }

  /// Quick Action Button
  static Widget quickButton(IconData icon, String label) {
    return Column(
      children: [
        CircleAvatar(radius: 24, child: Icon(icon)),
        const SizedBox(height: 6),
        Text(label),
      ],
    );
  }
}

