import 'package:json_annotation/json_annotation.dart';

part 'transaction_history.g.dart';

@JsonSerializable()
class TransactionHistory {
  final String type;
  final double amount;
  final DateTime date;

  TransactionHistory({
    required this.type,
    required this.amount,
    required this.date,
  });

  factory TransactionHistory.fromJson(Map<String, dynamic> json) => _$TransactionHistoryFromJson(json);
  Map<String, dynamic> toJson() => _$TransactionHistoryToJson(this);
}
