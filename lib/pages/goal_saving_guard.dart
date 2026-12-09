import '../database/db_helper.dart';
import '../models/saving_goal_model.dart';

enum SavingStatus { ok, exceeds, alreadyFull, notFound }

class SavingResult {
  final SavingStatus status;

  final SavingGoalModel? goal;
  final bool completed;
  final double remaining;

  const SavingResult(
    this.status, {
    this.goal,
    this.completed = false,
    this.remaining = 0,
  });

  bool get ok => status == SavingStatus.ok;
}

extension SafeSaving on DBHelper {

  Future<SavingResult> addSavingSafe({
    required int userId,
    required int goalId,
    required double amount,
  }) async {
    final fresh = await getSavingGoal(goalId);
    if (fresh == null) return const SavingResult(SavingStatus.notFound);

    final remaining = fresh.targetAmount - fresh.currentAmount;

    if (remaining <= 0.001) {
      await deleteSavingGoal(goalId);
      return SavingResult(SavingStatus.alreadyFull, goal: fresh);
    }

    if (amount > remaining + 0.001) {
      return SavingResult(
        SavingStatus.exceeds,
        goal: fresh,
        remaining: remaining,
      );
    }

    await addSavingToGoal(userId: userId, goal: fresh, amount: amount);

    final completed = amount >= remaining - 0.001;
    if (completed) {
      await deleteSavingGoal(goalId);
    }

    return SavingResult(SavingStatus.ok, goal: fresh, completed: completed);
  }
}
