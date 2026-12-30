enum ExpenseType {
  purchase('purchase'),
  insurancePremium('insurance_premium'),
  warranty('warranty'),
  repair('repair'),
  maintenance('maintenance'),
  accessories('accessories'),
  other('other');

  const ExpenseType(this.dbValue);
  final String dbValue;
}

class Expense {
  const Expense({
    required this.assetId,
    required this.type,
    required this.amount,
    required this.date,
  });

  final String assetId;
  final ExpenseType type;
  final double amount;
  final DateTime date;
}
