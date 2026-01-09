import '../entities/expense.dart';
import '../repositories/expenses_repository.dart';

class AddOrUpdateExpenseUseCase {
  final ExpensesRepository repo;
  AddOrUpdateExpenseUseCase(this.repo);

  Future<Expense> call(Expense expense) async {
    if (expense.description.trim().length < 3) {
      throw Exception('La descripción debe tener al menos 3 caracteres');
    }
    if (expense.amount <= 0) throw Exception('El monto debe ser mayor a 0');
    if (expense.date.isAfter(DateTime.now()))
      throw Exception('La fecha no puede ser futura');
    return repo.upsert(expense);
  }
}
