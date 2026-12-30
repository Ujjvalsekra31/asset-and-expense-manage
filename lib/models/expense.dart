enum ExpenseType {
  purchase('purchase', 'Purchase'),
  insurancePremium('insurance_premium', 'Insurance Premium'),
  warranty('warranty', 'Warranty'),
  repair('repair', 'Repair'),
  maintenance('maintenance', 'Maintenance'),
  accessories('accessories', 'Accessories'),
  other('other', 'Other');

  const ExpenseType(this.dbValue, this.label);
  final String dbValue;
  final String label;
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