import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

class MoodScanScreen extends StatefulWidget {
  const MoodScanScreen({super.key});

  @override
  State<MoodScanScreen> createState() => _MoodScanScreenState();
}

class _MoodScanScreenState extends State<MoodScanScreen> {
  final TextEditingController _memoController = TextEditingController();

  String? selectedEmoji;
  String? analyzedMood;

  final List<String> emojis = ['😊', '😢', '😡', '😱', '😍', '😴'];

  final Map<String, String> moodKeywords = {
    'happy': 'Happy',
    'khush': 'Happy',
    'excited': 'Excited',
    'thrilled': 'Excited',
    'sad': 'Sad',
    'dukh': 'Sad',
    'angry': 'Angry',
    'gussa': 'Angry',
    'tired': 'Tired',
    'thaka': 'Tired',
    'love': 'Loved',
    'pyar': 'Loved',
  };

  Box? memoBox;

  @override
  void initState() {
    super.initState();
    _openBox();
  }

  Future<void> _openBox() async {
    memoBox = await Hive.openBox('memos');
    setState(() {});
  }

  void analyzeMood(String text) {
    String lowerText = text.toLowerCase();
    String detected = 'Neutral';

    // Check text keywords first
    for (var keyword in moodKeywords.keys) {
      if (lowerText.contains(keyword)) {
        detected = moodKeywords[keyword]!;
        break;
      }
    }

    // Override mood if an emoji is selected
    if (selectedEmoji != null) {
      switch (selectedEmoji) {
        case '😊':
          detected = 'Happy';
          break;
        case '😢':
          detected = 'Sad';
          break;
        case '😡':
          detected = 'Angry';
          break;
        case '😱':
          detected = 'Surprised';
          break;
        case '😍':
          detected = 'Loved';
          break;
        case '😴':
          detected = 'Tired';
          break;
        default:
          break;
      }
    }

    setState(() {
      analyzedMood = detected;
    });
  }

  void saveMemo() {
    if (memoBox == null) return;
    if (_memoController.text.trim().isEmpty && selectedEmoji == null) return;

    // Make sure mood is analyzed before saving
    analyzeMood(_memoController.text);

    final now = DateTime.now();
    memoBox!.add({
      'date': now.toIso8601String(),
      'emoji': selectedEmoji ?? '',
      'memo': _memoController.text.trim(),
      'detectedMood': analyzedMood ?? 'Neutral',
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Your feeling has been saved!')),
    );

    _memoController.clear();
    setState(() {
      selectedEmoji = null;
      analyzedMood = null;
    });
  }

  void deleteMemo(int index) {
    memoBox!.deleteAt(index);
    setState(() {});
  }

  List<Map> getSavedMemos() {
    if (memoBox == null) return [];
    // Reverse to show latest first
    return memoBox!.values.cast<Map>().toList().reversed.toList();
  }

  @override
  void dispose() {
    _memoController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final savedMemos = getSavedMemos();

    return Scaffold(
      appBar: AppBar(title: const Text('Mood Scan'), centerTitle: true),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'How are you feeling today?',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 10,
                children: emojis
                    .map(
                      (e) => ChoiceChip(
                        label: Text(e, style: const TextStyle(fontSize: 24)),
                        selected: selectedEmoji == e,
                        onSelected: (val) {
                          setState(() {
                            selectedEmoji = val ? e : null;
                          });
                        },
                      ),
                    )
                    .toList(),
              ),
              const SizedBox(height: 20),
              const Text(
                'Write how you feel:',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _memoController,
                maxLines: 5,
                decoration: InputDecoration(
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  hintText: 'Type your feelings here...',
                ),
              ),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  ElevatedButton(
                    onPressed: () {
                      analyzeMood(_memoController.text);
                      FocusScope.of(context).unfocus();
                    },
                    child: const Text('Analyze Mood'),
                  ),
                  ElevatedButton(
                    onPressed: saveMemo,
                    child: const Text('Save Feeling'),
                  ),
                ],
              ),
              const SizedBox(height: 30),
              if (selectedEmoji != null || analyzedMood != null)
                Center(
                  child: Column(
                    children: [
                      if (selectedEmoji != null)
                        Text(
                          'Emoji Selected: $selectedEmoji',
                          style: const TextStyle(fontSize: 24),
                        ),
                      if (analyzedMood != null)
                        Text(
                          'Detected Mood: $analyzedMood',
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                    ],
                  ),
                ),
              const SizedBox(height: 30),
              const Text(
                'Your Saved Feelings:',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),
              if (savedMemos.isEmpty) const Text("No saved feelings yet."),
              ...savedMemos.asMap().entries.map((entry) {
                final idx = entry.key;
                final m = entry.value;
                return Card(
                  child: ListTile(
                    leading: Text(
                      m['emoji'] ?? '',
                      style: const TextStyle(fontSize: 24),
                    ),
                    title: Text(m['memo'] ?? ''),
                    subtitle: Text(
                      'Detected Mood: ${m['detectedMood']}\nDate: ${m['date'].split("T")[0]}',
                    ),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete, color: Colors.red),
                      onPressed: () => deleteMemo(savedMemos.length - idx - 1),
                    ),
                  ),
                );
              }),
            ],
          ),
        ),
      ),
    );
  }
}
