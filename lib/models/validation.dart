class Validation {
  final String id;
  final String studentId;
  final String studentName;
  final DateTime date;
  final bool isValid;
  final double amount;

  Validation({
    required this.id,
    required this.studentId,
    required this.studentName,
    required this.date,
    required this.isValid,
    required this.amount,
  });

  factory Validation.fromJson(Map<String, dynamic> json) {
    return Validation(
      id: json['_id'] ?? '',
      studentId: json['student']['_id'] ?? '',
      studentName: json['student'] != null 
          ? '${json['student']['firstName']} ${json['student']['lastName']}'
          : 'Inconnu',
      date: DateTime.parse(json['date']),
      isValid: json['isValid'] ?? false,
      amount: (json['amount'] ?? 0).toDouble(),
    );
  }
}
