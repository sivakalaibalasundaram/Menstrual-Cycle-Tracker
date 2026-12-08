

class UserHealthData {
  String name;
  double height; // in cm
  double weight; // in kg
  DateTime lastMenstrualPeriod;
  int cycleLength; // in days
  List<String> conditions; // e.g., "PCOD", "PCOS", "None"
  bool hasPcos; // Helper for easy checking

  UserHealthData({
    required this.name,
    required this.height,
    required this.weight,
    required this.lastMenstrualPeriod,
    required this.cycleLength,
    this.conditions = const [],
    this.hasPcos = false,
  });

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'height': height,
      'weight': weight,
      'lastMenstrualPeriod': lastMenstrualPeriod.toIso8601String(),
      'cycleLength': cycleLength,
      'conditions': conditions,
      'hasPcos': hasPcos,
    };
  }

  factory UserHealthData.fromJson(Map<String, dynamic> json) {
    return UserHealthData(
      name: json['name'],
      height: json['height'],
      weight: json['weight'],
      lastMenstrualPeriod: DateTime.parse(json['lastMenstrualPeriod']),
      cycleLength: json['cycleLength'],
      conditions: List<String>.from(json['conditions'] ?? []),
      hasPcos: json['hasPcos'] ?? false,
    );
  }

  // Helper calculation for BMI
  double get bmi => weight / ((height / 100) * (height / 100));

  @override
  String toString() {
    return 'UserHealthData(name: $name, height: $height, weight: $weight, bmi: ${bmi.toStringAsFixed(1)})';
  }
}
