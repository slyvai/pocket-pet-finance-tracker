import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../models/pet_model.dart';
import '../models/saving_goal_model.dart';
import '../models/transaction_model.dart';

class DBHelper {
  DBHelper._internal();
  static final DBHelper instance = DBHelper._internal();

  static Database? _db;

  Future<Database> get database async {
    if (_db != null) return _db!;
    _db = await _initDB();
    return _db!;
  }

  Future<Database> _initDB() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'finance_pet_tracker.db');

    return openDatabase(
      path,
      version: 4,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE users (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        firstName TEXT NOT NULL,
        lastName TEXT NOT NULL,
        email TEXT NOT NULL UNIQUE,
        password TEXT NOT NULL,
        passwordSalt TEXT NOT NULL DEFAULT ''
      )
    ''');

    await db.execute('''
      CREATE TABLE transactions (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        userId INTEGER NOT NULL DEFAULT 0,
        type TEXT NOT NULL,
        amount REAL NOT NULL,
        category TEXT NOT NULL,
        date TEXT NOT NULL,
        note TEXT,
        goalId INTEGER
      )
    ''');

    await db.execute('''
      CREATE TABLE saving_goals (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        userId INTEGER NOT NULL DEFAULT 0,
        name TEXT NOT NULL,
        targetAmount REAL NOT NULL,
        currentAmount REAL NOT NULL DEFAULT 0,
        iconKey TEXT NOT NULL DEFAULT 'education'
      )
    ''');

    await db.execute('''
      CREATE TABLE goal_activities (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        goalId INTEGER NOT NULL,
        userId INTEGER NOT NULL DEFAULT 0,
        amount REAL NOT NULL,
        date TEXT NOT NULL
      )
    ''');


    await db.execute('''
      CREATE TABLE pet (
        id INTEGER PRIMARY KEY,
        name TEXT NOT NULL,
        exp INTEGER NOT NULL DEFAULT 0,
        level INTEGER NOT NULL DEFAULT 1,
        lastFed TEXT
      )
    ''');


    await db.execute('''
      CREATE TABLE user_pet (
        userId INTEGER PRIMARY KEY,
        petId INTEGER NOT NULL,
        exp INTEGER NOT NULL DEFAULT 0,
        level INTEGER NOT NULL DEFAULT 1,
        lastFed TEXT NOT NULL DEFAULT ''
      )
    ''');

    await db.execute('''
      CREATE TABLE food_items (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        userId INTEGER NOT NULL DEFAULT 0,
        name TEXT NOT NULL,
        emoji TEXT NOT NULL,
        quantity INTEGER NOT NULL DEFAULT 0,
        expValue INTEGER NOT NULL DEFAULT 10
      )
    ''');

    await db.insert('pet', {
      'id': 1,
      'name': 'Momo',
      'exp': 0,
      'level': 1,
      'lastFed': '',
    });

    await db.insert('pet', {
      'id': 2,
      'name': 'Lala',
      'exp': 0,
      'level': 1,
      'lastFed': '',
    });
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await db.execute(
          'ALTER TABLE transactions ADD COLUMN userId INTEGER NOT NULL DEFAULT 0');
      await db.execute(
          'ALTER TABLE saving_goals ADD COLUMN userId INTEGER NOT NULL DEFAULT 0');
      await db.execute(
          'ALTER TABLE food_items ADD COLUMN userId INTEGER NOT NULL DEFAULT 0');

      await db.execute(
          'ALTER TABLE user_pet ADD COLUMN exp INTEGER NOT NULL DEFAULT 0');
      await db.execute(
          'ALTER TABLE user_pet ADD COLUMN level INTEGER NOT NULL DEFAULT 1');
      await db.execute(
          "ALTER TABLE user_pet ADD COLUMN lastFed TEXT NOT NULL DEFAULT ''");

      await db.execute(
          "ALTER TABLE users ADD COLUMN passwordSalt TEXT NOT NULL DEFAULT ''");
    }

    if (oldVersion < 4) {
      await db.execute('ALTER TABLE transactions ADD COLUMN goalId INTEGER');
      await db.execute('''
        UPDATE transactions
        SET goalId = (
          SELECT ga.goalId FROM goal_activities ga
          WHERE ga.userId = transactions.userId
            AND ga.amount = transactions.amount
            AND ga.date = transactions.date
          LIMIT 1
        )
        WHERE type = 'saving' AND goalId IS NULL
      ''');
    }
  }

  // ---------------- Transactions ----------------

  Future<int> insertTransaction(int userId, TransactionModel tx) async {
    final db = await database;
    final map = tx.toMap()..remove('id');
    map['userId'] = userId;
    return db.insert('transactions', map);
  }

  Future<List<TransactionModel>> getTransactions(int userId,
      {int? limit}) async {
    final db = await database;
    final maps = await db.query(
      'transactions',
      where: 'userId = ?',
      whereArgs: [userId],
      orderBy: 'date DESC, id DESC',
      limit: limit,
    );
    return maps.map((m) => TransactionModel.fromMap(m)).toList();
  }

  Future<double> getTotalByType(int userId, TxType type) async {
    final db = await database;
    final result = await db.rawQuery(
      'SELECT SUM(amount) as total FROM transactions WHERE type = ? AND userId = ?',
      [type == TxType.saving ? 'saving' : 'expense', userId],
    );
    final total = result.first['total'];
    return total == null ? 0 : (total as num).toDouble();
  }

  Future<List<TransactionModel>> getTransactionsByMonth(
      int userId, DateTime month) async {
    final db = await database;
    final maps = await db.query(
      'transactions',
      where: 'userId = ? AND date LIKE ?',
      whereArgs: [userId, '${_monthPrefix(month)}%'],
      orderBy: 'date DESC, id DESC',
    );
    return maps.map((m) => TransactionModel.fromMap(m)).toList();
  }

  Future<double> getTotalByTypeForMonth(
      int userId, TxType type, DateTime month) async {
    final db = await database;
    final result = await db.rawQuery(
      'SELECT SUM(amount) as total FROM transactions '
      'WHERE type = ? AND userId = ? AND date LIKE ?',
      [
        type == TxType.saving ? 'saving' : 'expense',
        userId,
        '${_monthPrefix(month)}%',
      ],
    );
    final total = result.first['total'];
    return total == null ? 0 : (total as num).toDouble();
  }

  String _monthPrefix(DateTime m) =>
      '${m.year.toString().padLeft(4, '0')}-${m.month.toString().padLeft(2, '0')}';

  // ---------------- Saving goals ----------------

  Future<List<SavingGoalModel>> getSavingGoals(int userId) async {
    final db = await database;
    final maps = await db.query(
      'saving_goals',
      where: 'userId = ?',
      whereArgs: [userId],
      orderBy: 'id ASC',
    );
    return maps.map((m) => SavingGoalModel.fromMap(m)).toList();
  }

  Future<int> insertSavingGoal(int userId, SavingGoalModel goal) async {
    final db = await database;
    final map = goal.toMap()..remove('id');
    map['userId'] = userId;
    return db.insert('saving_goals', map);
  }

  Future<SavingGoalModel?> getSavingGoal(int goalId) async {
    final db = await database;
    final maps = await db.query(
      'saving_goals',
      where: 'id = ?',
      whereArgs: [goalId],
    );
    return maps.isEmpty ? null : SavingGoalModel.fromMap(maps.first);
  }

  Future<void> updateSavingGoal(SavingGoalModel goal) async {
    final db = await database;
    await db.update(
      'saving_goals',
      {
        'name': goal.name,
        'targetAmount': goal.targetAmount,
        'iconKey': goal.iconKey,
      },
      where: 'id = ?',
      whereArgs: [goal.id],
    );
  }

  Future<void> deleteSavingGoal(int goalId, {bool deleteHistory = false}) async {
    final db = await database;
    await db.transaction((txn) async {
      if (deleteHistory) {
        await txn.delete('transactions',
            where: 'goalId = ? AND type = ?', whereArgs: [goalId, 'saving']);
      }
      await txn.delete('goal_activities',
          where: 'goalId = ?', whereArgs: [goalId]);
      await txn.delete('saving_goals', where: 'id = ?', whereArgs: [goalId]);
    });
  }

  Future<void> addSavingToGoal({
    required int userId,
    required SavingGoalModel goal,
    required double amount,
  }) async {
    final db = await database;
    final now = DateTime.now().toString().substring(0, 19); // yyyy-MM-dd HH:mm:ss

    await db.transaction((txn) async {
      await txn.rawUpdate(
        'UPDATE saving_goals SET currentAmount = currentAmount + ? WHERE id = ?',
        [amount, goal.id],
      );
      await txn.insert('goal_activities', {
        'goalId': goal.id,
        'userId': userId,
        'amount': amount,
        'date': now,
      });
      await txn.insert('transactions', {
        'userId': userId,
        'type': 'saving',
        'amount': amount,
        'category': goal.name,
        'date': now,
        'note': 'Saving goal: ${goal.name}',
        'goalId': goal.id,
      });
    });
  }

  Future<List<GoalActivity>> getGoalActivities(int goalId) async {
    final db = await database;
    final maps = await db.query(
      'goal_activities',
      where: 'goalId = ?',
      whereArgs: [goalId],
      orderBy: 'date DESC, id DESC',
    );
    return maps.map((m) => GoalActivity.fromMap(m)).toList();
  }

  Future<void> addToSavingGoal(int goalId, double amount) async {
    final db = await database;
    await db.rawUpdate(
      'UPDATE saving_goals SET currentAmount = currentAmount + ? WHERE id = ?',
      [amount, goalId],
    );
  }

  // ---------------- Pet ----------------

  Future<PetModel> getPet(int userId) async {
    var pet = await getSelectedPet(userId);
    if (pet == null) {
      await selectPet(userId, 1);
      pet = await getSelectedPet(userId);
    }
    return pet!;
  }

  Future<void> updatePet(int userId, PetModel pet) async {
    final db = await database;
    await db.update(
      'user_pet',
      {
        'exp': pet.exp,
        'level': pet.level,
        'lastFed': pet.lastFed ?? '',
      },
      where: 'userId = ?',
      whereArgs: [userId],
    );
  }


  Future<void> selectPet(int userId, int petId) async {
    final db = await database;
    final updated = await db.update(
      'user_pet',
      {'petId': petId},
      where: 'userId = ?',
      whereArgs: [userId],
    );
    if (updated == 0) {
      await db.insert('user_pet', {
        'userId': userId,
        'petId': petId,
        'exp': 0,
        'level': 1,
        'lastFed': '',
      });
    }
  }


  Future<PetModel?> getSelectedPet(int userId) async {
    final db = await database;

    final result = await db.rawQuery('''
      SELECT pet.id AS id, pet.name AS name,
             user_pet.exp AS exp, user_pet.level AS level,
             user_pet.lastFed AS lastFed
      FROM user_pet
      INNER JOIN pet ON pet.id = user_pet.petId
      WHERE user_pet.userId = ?
    ''', [userId]);

    if (result.isEmpty) return null;
    return PetModel.fromMap(result.first);
  }

  // ---------------- Food items ----------------

  Future<List<FoodItem>> getFoodItems(int userId) async {
    final db = await database;
    final maps = await db.query(
      'food_items',
      where: 'userId = ?',
      whereArgs: [userId],
      orderBy: 'id ASC',
    );
    return maps.map((m) => FoodItem.fromMap(m)).toList();
  }


  Future<void> grantFood(int userId, String name, String emoji,
      {int amount = 1}) async {
    final db = await database;
    final existing = await db.query(
      'food_items',
      where: 'name = ? AND userId = ?',
      whereArgs: [name, userId],
    );
    if (existing.isEmpty) {
      await db.insert('food_items', {
        'userId': userId,
        'name': name,
        'emoji': emoji,
        'quantity': amount,
        'expValue': 10,
      });
    } else {
      await db.rawUpdate(
        'UPDATE food_items SET quantity = quantity + ? WHERE name = ? AND userId = ?',
        [amount, name, userId],
      );
    }
  }

  Future<void> consumeFood(int foodId) async {
    final db = await database;
    await db.rawUpdate(
      'UPDATE food_items SET quantity = quantity - 1 WHERE id = ? AND quantity > 0',
      [foodId],
    );
  }

  // ---------------- Users ----------------

  String _newSalt() {
    final rnd = Random.secure();
    return base64UrlEncode(List<int>.generate(16, (_) => rnd.nextInt(256)));
  }

  String _hash(String password, String salt) =>
      sha256.convert(utf8.encode('$salt:$password')).toString();


  Future<int> registerUser({
    required String firstName,
    required String lastName,
    required String email,
    required String password,
  }) async {
    final db = await database;
    final normalizedEmail = email.trim().toLowerCase();

    final existingUser = await db.query(
      'users',
      where: 'email = ?',
      whereArgs: [normalizedEmail],
    );
    if (existingUser.isNotEmpty) return -1;

    final salt = _newSalt();
    final userId = await db.insert('users', {
      'firstName': firstName.trim(),
      'lastName': lastName.trim(),
      'email': normalizedEmail,
      'password': _hash(password, salt),
      'passwordSalt': salt,
    });


    return userId;
  }


  Future<Map<String, Object?>?> loginUser({
    required String email,
    required String password,
  }) async {
    final db = await database;

    final result = await db.query(
      'users',
      where: 'email = ?',
      whereArgs: [email.trim().toLowerCase()],
    );
    if (result.isEmpty) return null;

    final user = result.first;
    final salt = (user['passwordSalt'] as String?) ?? '';
    final stored = user['password'] as String;

    if (salt.isEmpty) {
      if (stored != password) return null;
      final newSalt = _newSalt();
      await db.update(
        'users',
        {'password': _hash(password, newSalt), 'passwordSalt': newSalt},
        where: 'id = ?',
        whereArgs: [user['id']],
      );
      return user;
    }

    return _hash(password, salt) == stored ? user : null;
  }

  Future<Map<String, Object?>?> getUserById(int userId) async {
    final db = await database;
    final result =
    await db.query('users', where: 'id = ?', whereArgs: [userId]);
    return result.isEmpty ? null : result.first;
  }

  Future<int> updateUser({
    required int id,
    required String firstName,
    required String lastName,
    required String email,
  }) async {
    final db = await database;
    final cleanEmail = email.trim();

    final existing = await db.query(
      'users',
      where: 'email = ? AND id != ?',
      whereArgs: [cleanEmail, id],
    );
    if (existing.isNotEmpty) return -1;

    await db.update(
      'users',
      {
        'firstName': firstName.trim(),
        'lastName': lastName.trim(),
        'email': cleanEmail,
      },
      where: 'id = ?',
      whereArgs: [id],
    );
    return 1;
  }
}

