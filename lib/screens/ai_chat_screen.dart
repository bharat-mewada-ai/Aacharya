import 'dart:async';
import 'package:flutter/material.dart';
import 'package:speech_to_text/speech_to_text.dart';

// --- Sample data for AQI ---
final Map<String, double> cityAQI = {
  "bhopal": 85,
  "indore": 95,
  "delhi": 160,
  "mumbai": 70,
  "bangalore": 60,
  "chennai": 65,
  "kolkata": 100,
  "pune": 65,
  "hyderabad": 70,
  "ahmedabad": 80,
  "jaipur": 90,
  "lucknow": 120,
  "gurgaon": 140,
};

// --- Nearby doctors sample data ---
final Map<String, List<Map<String, String>>> nearbyDoctorsData = {
  "bhopal": [
    {
      "name": "Dr Avadhesh Khare",
      "specialty": "Cardiologist",
      "phone": "+917987537025",
    },
    {
      "name": "Dr Priya Sharma",
      "specialty": "General Physician",
      "phone": "+917876543210",
    },
  ],
  "delhi": [
    {
      "name": "Dr Sunil Gupta",
      "specialty": "General Physician",
      "phone": "+911123456789",
    },
    {
      "name": "Dr Aditi Sharma",
      "specialty": "Cardiologist",
      "phone": "+911198765432",
    },
  ],
  "mumbai": [
    {
      "name": "Dr Rahul Mehta",
      "specialty": "Cardiologist",
      "phone": "+912223334444",
    },
    {
      "name": "Dr Neha Kapoor",
      "specialty": "General Physician",
      "phone": "+912221234567",
    },
  ],
  "bangalore": [
    {
      "name": "Dr Anil Kumar",
      "specialty": "Cardiologist",
      "phone": "+918027777777",
    },
    {
      "name": "Dr Meera Iyer",
      "specialty": "General Physician",
      "phone": "+918026666666",
    },
  ],
};

// --- Vitamin daily intake table ---
final List<Map<String, String>> vitaminsData = [
  {
    "Vitamin": "A",
    "Role": "Vision, Immunity",
    "Daily Intake": "900 mcg (men), 700 mcg (women)",
  },
  {
    "Vitamin": "B1",
    "Role": "Energy metabolism",
    "Daily Intake": "1.2 mg (men), 1.1 mg (women)",
  },
  {
    "Vitamin": "B2",
    "Role": "Energy metabolism",
    "Daily Intake": "1.3 mg (men), 1.1 mg (women)",
  },
  {
    "Vitamin": "B3",
    "Role": "Energy metabolism",
    "Daily Intake": "16 mg (men), 14 mg (women)",
  },
  {
    "Vitamin": "B6",
    "Role": "Brain development, metabolism",
    "Daily Intake": "1.3-1.7 mg",
  },
  {
    "Vitamin": "B12",
    "Role": "Red blood cell formation",
    "Daily Intake": "2.4 mcg",
  },
  {
    "Vitamin": "C",
    "Role": "Antioxidant, immunity",
    "Daily Intake": "90 mg (men), 75 mg (women)",
  },
  {"Vitamin": "D", "Role": "Bone health", "Daily Intake": "600 IU"},
  {"Vitamin": "E", "Role": "Antioxidant", "Daily Intake": "15 mg"},
  {
    "Vitamin": "K",
    "Role": "Blood clotting",
    "Daily Intake": "120 mcg (men), 90 mcg (women)",
  },
];

// --- Diet table per age group ---
final Map<String, List<Map<String, String>>> dietTable = {
  "5-12": [
    {
      "food": "Rice",
      "carbs": "25g",
      "protein": "3g",
      "fat": "0.3g",
      "vitamins": "B1, B3",
      "quantity": "100g",
    },
    {
      "food": "Milk",
      "carbs": "5g",
      "protein": "3g",
      "fat": "3.5g",
      "vitamins": "B2, B12, Ca",
      "quantity": "100ml",
    },
    {
      "food": "Peanuts",
      "carbs": "6g",
      "protein": "7g",
      "fat": "14g",
      "vitamins": "E, B3",
      "quantity": "30g",
    },
  ],
  "13-18": [
    {
      "food": "Rice",
      "carbs": "28g",
      "protein": "3g",
      "fat": "0.3g",
      "vitamins": "B1, B3",
      "quantity": "100g",
    },
    {
      "food": "Milk",
      "carbs": "5g",
      "protein": "3g",
      "fat": "3.5g",
      "vitamins": "B2, B12, Ca",
      "quantity": "150ml",
    },
    {
      "food": "Soya",
      "carbs": "10g",
      "protein": "12g",
      "fat": "6g",
      "vitamins": "B1, B2, K",
      "quantity": "50g",
    },
  ],
  "19-50": [
    {
      "food": "Rice",
      "carbs": "28g",
      "protein": "3g",
      "fat": "0.3g",
      "vitamins": "B1, B3",
      "quantity": "100g",
    },
    {
      "food": "Milk",
      "carbs": "5g",
      "protein": "3g",
      "fat": "3.5g",
      "vitamins": "B2, B12, Ca",
      "quantity": "200ml",
    },
    {
      "food": "Peanuts",
      "carbs": "6g",
      "protein": "7g",
      "fat": "14g",
      "vitamins": "E, B3",
      "quantity": "30g",
    },
  ],
  "50+": [
    {
      "food": "Rice",
      "carbs": "25g",
      "protein": "3g",
      "fat": "0.3g",
      "vitamins": "B1, B3",
      "quantity": "80g",
    },
    {
      "food": "Milk",
      "carbs": "5g",
      "protein": "3g",
      "fat": "3.5g",
      "vitamins": "B2, B12, Ca",
      "quantity": "150ml",
    },
    {
      "food": "Soya",
      "carbs": "10g",
      "protein": "12g",
      "fat": "6g",
      "vitamins": "B1, B2, K",
      "quantity": "50g",
    },
  ],
};

void main() {
  runApp(const AacharyaApp());
}

class AacharyaApp extends StatelessWidget {
  const AacharyaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Aacharya',
      theme: ThemeData(
        primaryColor: Colors.green,
        scaffoldBackgroundColor: Colors.white,
      ),
      home: const AssistantScreen(),
    );
  }
}

class AssistantScreen extends StatefulWidget {
  const AssistantScreen({super.key});

  @override
  State<AssistantScreen> createState() => _AssistantScreenState();
}

class _AssistantScreenState extends State<AssistantScreen> {
  final SpeechToText _speech = SpeechToText();
  final TextEditingController _textController = TextEditingController();
  bool _isListening = false;
  bool _isThinking = false;
  String _language = "en-US";
  final List<Map<String, String>> _messages = [];
  int? userAge;

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  Future<void> _listen() async {
    if (!_isListening) {
      bool available = await _speech.initialize();
      if (available) {
        setState(() {
          _isListening = true;
          _isThinking = false;
        });

        _speech.listen(
          localeId: _language,
          onResult: (result) {
            if (result.finalResult) {
              _speech.stop();
              _addUserMessage(result.recognizedWords);
            }
          },
        );
      }
    }
  }

  void _addUserMessage(String text) {
    if (text.trim().isEmpty) return;

    setState(() {
      _messages.add({"role": "user", "text": text});
      _isListening = false;
      _isThinking = true;
      _textController.clear();
    });

    _processAIResponse(text);
  }

  Future<void> _processAIResponse(String userText) async {
    await Future.delayed(const Duration(milliseconds: 500));
    String text = userText.toLowerCase();
    String reply = "";

    // --- Serious issues detection ---
    List<String> seriousKeywords = [
      "cancer",
      "tumor",
      "heart attack",
      "stroke",
      "breathing problem",
      "asthma",
      "severe fever",
      "chest pain",
    ];
    bool isSerious = seriousKeywords.any((kw) => text.contains(kw));

    // --- City extraction ---
    String city = _extractCity(text);

    // --- Handle serious issues ---
    if (isSerious) {
      if (text.contains("near me") && city.isEmpty) {
        reply =
            "This seems serious. Please consult a nearby doctor immediately.";
      } else if (city.isNotEmpty && nearbyDoctorsData.containsKey(city)) {
        reply =
            "This seems serious. Here are doctors in ${city.capitalize()}:\n";
        for (var d in nearbyDoctorsData[city]!) {
          reply += "${d['name']} (${d['specialty']}), Contact: ${d['phone']}\n";
        }
      } else {
        reply = "This seems serious. Please consult a doctor immediately.";
      }
    }
    // --- Greetings ---
    else if (text.contains("hello") ||
        text.contains("hi") ||
        text.contains("hey")) {
      reply =
          "Hello! How can I assist you with health, diet, vitamins, mental health, or nearby doctors?";
    }
    // --- Age input ---
    else if (RegExp(r'\b(\d{1,2})\b').hasMatch(text) && userAge == null) {
      userAge = int.tryParse(
        RegExp(r'\b(\d{1,2})\b').firstMatch(text)!.group(0)!,
      );
      reply =
          "Got it! You are $userAge years old. Ask me about diet, exercise, vitamins, or health tips.";
    }
    // --- AQI query ---
    else if (text.contains("aqi")) {
      if (city.isNotEmpty && cityAQI.containsKey(city)) {
        reply =
            "The average AQI in ${city.capitalize()} is ${cityAQI[city]}. Stay safe!";
      } else {
        reply = "Please provide your city to get AQI info.";
      }
    }
    // --- Doctors query ---
    else if (text.contains("doctor") || text.contains("hospital")) {
      if (text.contains("near me") && city.isEmpty) {
        reply = "Please provide your city to suggest nearby doctors.";
      } else if (city.isNotEmpty && nearbyDoctorsData.containsKey(city)) {
        reply = "Here are doctors near ${city.capitalize()}:\n";
        for (var d in nearbyDoctorsData[city]!) {
          reply += "${d['name']} (${d['specialty']}), Contact: ${d['phone']}\n";
        }
      } else {
        reply =
            "I don't have doctor data for this location. Please consult a nearby doctor.";
      }
    }
    // --- Vitamins query ---
    else if (text.contains("vitamin") || text.contains("all vitamins")) {
      reply = _generateVitaminsTable();
    }
    // --- Diet / Nutrition query ---
    else if (text.contains("diet") ||
        text.contains("nutrition") ||
        text.contains("food") ||
        text.contains("meal plan")) {
      reply = _generateDietTable();
    }
    // --- Fallback health queries ---
    else {
      reply = _fallbackHealthResponse(text);
    }

    setState(() {
      _messages.add({"role": "ai", "text": reply});
      _isThinking = false;
    });
  }

  String _extractCity(String text) {
    for (var c in cityAQI.keys) {
      if (text.contains(c.toLowerCase())) return c;
    }
    return "";
  }

  String _generateDietTable() {
    String group = "19-50";
    if (userAge != null) {
      if (userAge! < 13)
        group = "5-12";
      else if (userAge! < 19)
        group = "13-18";
      else if (userAge! > 50)
        group = "50+";
    }

    List<Map<String, String>> table = dietTable[group]!;

    String result = "Recommended Indian diet for age $group:\n";
    for (var row in table) {
      result +=
          "${row['food']} - ${row['quantity']} (Carbs: ${row['carbs']}, Protein: ${row['protein']}, Fat: ${row['fat']}, Vitamins: ${row['vitamins']})\n";
    }
    return result;
  }

  String _generateVitaminsTable() {
    String result = "Vitamin | Role | Daily Intake\n";
    result += "-" * 50 + "\n";
    for (var v in vitaminsData) {
      result += "${v['Vitamin']} | ${v['Role']} | ${v['Daily Intake']}\n";
    }
    return result;
  }

  String _fallbackHealthResponse(String text) {
    text = text.toLowerCase();

    if (text.contains("tired") ||
        text.contains("sleepy") ||
        text.contains("fatigue") ||
        text.contains("exhausted")) {
      return "Feeling tired? Sleep 7-9 hrs, hydrate, eat balanced meals with protein & complex carbs. Light walks or stretching help boost energy.";
    }

    if (text.contains("what should i eat") ||
        text.contains("diet today") ||
        text.contains("meal plan") ||
        text.contains("what to eat")) {
      return _generateDietTable();
    }

    if (text.contains("exercise safe") ||
        text.contains("can i exercise") ||
        text.contains("workout safe") ||
        text.contains("physical activity")) {
      return "Exercise is generally safe. Start with walking or stretching. For chronic illness or high blood pressure, consult your doctor first.";
    }

    if (text.contains("sleep") ||
        text.contains("insomnia") ||
        text.contains("rest")) {
      return "Adults need 7-9 hours of sleep. Keep bedtime consistent, limit screens before bed, and sleep in a dark, quiet room.";
    }

    if (text.contains("water") || text.contains("hydration")) {
      return "Drink 7-10 glasses of water daily. It aids digestion, energy, and skin health.";
    }

    if (text.contains("stress") ||
        text.contains("depression") ||
        text.contains("anxiety") ||
        text.contains("mental")) {
      return "Feeling stressed or anxious? Try deep breathing, meditation, journaling, or connect with friends. Persistent symptoms? Seek professional help.";
    }

    if (text.contains("weight") ||
        text.contains("gain") ||
        text.contains("lose")) {
      return "For weight management, balance calories, eat more protein, include vegetables, fruits, whole grains, and exercise regularly. Avoid processed foods.";
    }

    return "I understand your query. You can ask me about diet, meal plans, vitamins, exercise, sleep, hydration, stress, weight, or nearby doctors.";
  }

  void _toggleLanguage() {
    setState(() {
      _language = _language == "en-US" ? "hi-IN" : "en-US";
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        centerTitle: true,
        title: const Text(
          "Aacharya",
          style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.language, color: Colors.green),
            onPressed: _toggleLanguage,
          ),
        ],
      ),
      body: Column(
        children: [
          const SizedBox(height: 10),
          Text(
            _isListening
                ? "Listening..."
                : _isThinking
                ? "Aacharya is thinking..."
                : "Aacharya is ready",
            style: TextStyle(color: Colors.green.shade700, fontSize: 16),
          ),
          const Divider(height: 20),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: _messages.length,
              itemBuilder: (context, index) {
                final msg = _messages[index];
                final isUser = msg["role"] == "user";
                return Align(
                  alignment: isUser
                      ? Alignment.centerRight
                      : Alignment.centerLeft,
                  child: Container(
                    margin: const EdgeInsets.symmetric(vertical: 6),
                    padding: const EdgeInsets.all(14),
                    constraints: const BoxConstraints(maxWidth: 260),
                    decoration: BoxDecoration(
                      color: isUser
                          ? Colors.green.shade100
                          : Colors.grey.shade200,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Text(
                      msg["text"]!,
                      style: const TextStyle(fontSize: 15),
                    ),
                  ),
                );
              },
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: Stack(
                children: [
                  Container(
                    margin: const EdgeInsets.only(right: 60),
                    child: TextField(
                      controller: _textController,
                      textInputAction: TextInputAction.send,
                      onSubmitted: _addUserMessage,
                      decoration: InputDecoration(
                        hintText: "Type a message...",
                        contentPadding: const EdgeInsets.symmetric(
                          vertical: 12,
                          horizontal: 16,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(30),
                        ),
                        suffixIcon: IconButton(
                          icon: const Icon(Icons.send, color: Colors.green),
                          onPressed: () =>
                              _addUserMessage(_textController.text.trim()),
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    right: 0,
                    bottom: 0,
                    child: FloatingActionButton(
                      mini: true,
                      onPressed: _listen,
                      backgroundColor: Colors.green,
                      child: const Icon(Icons.mic),
                    ),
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

// --- String extension ---
extension StringCasingExtension on String {
  String capitalize() =>
      length > 0 ? '${this[0].toUpperCase()}${substring(1)}' : '';
}
