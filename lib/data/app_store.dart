import '../models/asset.dart';
import '../models/expense.dart';
import '../models/insurance.dart';

// Temporary in-memory data. Supabase calls will replace this.
class AppStore {
  static final List<Asset> assets = [];
  static final List<Expense> expenses = [];
  static final List<InsurancePolicy> policies = [];

  static void createAsset({
    required String name,
    required AssetCategory category,
    DateTime? date,
    double? price,
  }) {
    final id = DateTime.now().microsecondsSinceEpoch.toString();
    assets.add(
      Asset(id: id, name: name, category: category, purchaseDate: date),
    );
    if (price != null) {
      expenses.add(
        Expense(
          assetId: id,
          type: ExpenseType.purchase,
          amount: price,
          date: date ?? DateTime.now(),
        ),
      );
    }
  }

  static void addExpense(Expense expense) => expenses.add(expense);

  // The design allows only one purchase expense per asset.
  static bool hasPurchase(String assetId) => expenses.any(
        (e) => e.assetId == assetId && e.type == ExpenseType.purchase,
  );

  // Saves the policy and, if a premium was entered, its expense.
  static void addPolicy(InsurancePolicy policy) {
    policies.add(policy);
    final premium = policy.premiumAmount;
    if (premium != null) {
      final today = DateTime.now();
      expenses.add(
        Expense(
          assetId: policy.assetId,
          type: ExpenseType.insurancePremium,
          amount: premium,
          date: policy.startDate.isAfter(today) ? today : policy.startDate,
        ),
      );
    }
  }

  static List<InsurancePolicy> policiesFor(String assetId) =>
      policies.where((p) => p.assetId == assetId).toList();

  static double tco(String assetId) => expenses
      .where((e) => e.assetId == assetId)
      .fold(0.0, (sum, e) => sum + e.amount);

  static void clear() {
    assets.clear();
    expenses.clear();
    policies.clear();
  }
}