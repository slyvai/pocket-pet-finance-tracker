class PetModel {
  final int id;
  final String name;
  final int exp;
  final int level;
  final String lastFed; 

  PetModel({
    this.id = 1,
    this.name = 'Momo',
    this.exp = 0,
    this.level = 1,
    this.lastFed = '',
  });

  int get expToNextLevel => level * 100;

  double get expProgress =>
      expToNextLevel <= 0 ? 0 : (exp / expToNextLevel).clamp(0, 1);

  bool get isHungry {
    if (lastFed.isEmpty) return true;
    final last = DateTime.tryParse(lastFed);
    if (last == null) return true;
    return DateTime.now().difference(last).inHours >= 12;
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'exp': exp,
      'level': level,
      'lastFed': lastFed,
    };
  }

  factory PetModel.fromMap(Map<String, dynamic> map) {
    return PetModel(
      id: map['id'] as int,
      name: map['name'] as String,
      exp: map['exp'] as int,
      level: map['level'] as int,
      lastFed: map['lastFed'] as String? ?? '',
    );
  }

  PetModel copyWith({int? exp, int? level, String? lastFed}) {
    return PetModel(
      id: id,
      name: name,
      exp: exp ?? this.exp,
      level: level ?? this.level,
      lastFed: lastFed ?? this.lastFed,
    );
  }
}

class FoodItem {
  final int? id;
  final String name; 
  final String emoji; 
  final int quantity;
  final int expValue;

  FoodItem({
    this.id,
    required this.name,
    required this.emoji,
    required this.quantity,
    this.expValue = 10,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'emoji': emoji,
      'quantity': quantity,
      'expValue': expValue,
    };
  }

  factory FoodItem.fromMap(Map<String, dynamic> map) {
    return FoodItem(
      id: map['id'] as int?,
      name: map['name'] as String,
      emoji: map['emoji'] as String,
      quantity: map['quantity'] as int,
      expValue: map['expValue'] as int? ?? 10,
    );
  }

  FoodItem copyWith({int? quantity}) {
    return FoodItem(
      id: id,
      name: name,
      emoji: emoji,
      quantity: quantity ?? this.quantity,
      expValue: expValue,
    );
  }
}
