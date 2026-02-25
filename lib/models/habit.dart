import 'package:hive/hive.dart';

part 'habit.g.dart';

@HiveType(typeId: 0)
class Habit extends HiveObject {
  @HiveField(0)
  String name;

  @HiveField(1)
  bool done;

  @HiveField(2)
  Map<String, bool> dailyStatus; // key = 'Mon','Tue'.. value = ticked or not

  Habit({required this.name, this.done = false, Map<String, bool>? dailyStatus})
    : dailyStatus =
          dailyStatus ??
          {
            'Mon': false,
            'Tue': false,
            'Wed': false,
            'Thu': false,
            'Fri': false,
            'Sat': false,
            'Sun': false,
          };
}
