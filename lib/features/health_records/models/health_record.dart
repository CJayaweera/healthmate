class HealthRecord {
  int? id;
  String date; // yyyy-MM-dd
  int steps;
  int calories;
  int water; // ml

  HealthRecord({
    this.id,
    required this.date,
    required this.steps,
    required this.calories,
    required this.water,
  });

  // Create object from map (SQLite)
  factory HealthRecord.fromMap(Map<String, dynamic> map) => HealthRecord(
        id: map['id'] as int?,
        date: map['date'] as String,
        steps: map['steps'] as int,
        calories: map['calories'] as int,
        water: map['water'] as int,
      );

  // Convert object → Map (SQLite)
  Map<String, dynamic> toMap() => {
        'id': id,
        'date': date,
        'steps': steps,
        'calories': calories,
        'water': water,
      };

  // Convert object → JSON (for printing, APIs, logs, etc.)
  Map<String, dynamic> toJson() => {
        'id': id,
        'date': date,
        'steps': steps,
        'calories': calories,
        'water': water,
      };

  // Convert JSON → object (if needed later)
  factory HealthRecord.fromJson(Map<String, dynamic> json) => HealthRecord(
        id: json['id'],
        date: json['date'],
        steps: json['steps'],
        calories: json['calories'],
        water: json['water'],
      );
}
