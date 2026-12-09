class SavingGoalModel {
  final int? id;
  final String name;
  final double targetAmount;
  final double currentAmount;
  final String iconKey;

  const SavingGoalModel({
    this.id,
    required this.name,
    required this.targetAmount,
    this.currentAmount = 0,
    this.iconKey = 'education',
  });

  double get progress {
    if (targetAmount <= 0) return 0.0;
    return (currentAmount / targetAmount).clamp(0.0, 1.0).toDouble();
  }

  SavingGoalModel copyWith({
    String? name,
    double? targetAmount,
    double? currentAmount,
    String? iconKey,
  }) {
    return SavingGoalModel(
      id: id,
      name: name ?? this.name,
      targetAmount: targetAmount ?? this.targetAmount,
      currentAmount: currentAmount ?? this.currentAmount,
      iconKey: iconKey ?? this.iconKey,
    );
  }

  Map<String, Object?> toMap() => {
    if (id != null) 'id': id,
    'name': name,
    'targetAmount': targetAmount,
    'currentAmount': currentAmount,
    'iconKey': iconKey,
  };

  factory SavingGoalModel.fromMap(Map<String, Object?> m) {
    return SavingGoalModel(
      id: m['id'] as int?,
      name: m['name'] as String,
      targetAmount: (m['targetAmount'] as num).toDouble(),
      currentAmount: (m['currentAmount'] as num).toDouble(),
      iconKey: (m['iconKey'] as String?) ?? 'education',
    );
  }
}


class GoalActivity {
  final int id;
  final int goalId;
  final double amount;
  final String date;

  const GoalActivity({
    required this.id,
    required this.goalId,
    required this.amount,
    required this.date,
  });

  factory GoalActivity.fromMap(Map<String, Object?> m) => GoalActivity(
    id: m['id'] as int,
    goalId: m['goalId'] as int,
    amount: (m['amount'] as num).toDouble(),
    date: m['date'] as String,
  );
}