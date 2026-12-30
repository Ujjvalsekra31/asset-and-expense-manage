import '../models/asset.dart';
import '../models/expense.dart';
import '../models/insurance.dart';
import '../models/service_record.dart';
import '../models/warranty.dart';

// Temporary in-memory data. Supabase calls will replace this.
class AppStore {
  static final List<Asset> assets = [];
  static final List<Expense> expenses = [];
  static final List<InsurancePolicy> policies = [];
  static final List<Warranty> warranties = [];
  static final List<ServiceRecord> services = [];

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

  // Adds the money paid for a record. A future date counts as today.
  static void _addLinkedExpense(
      String assetId,
      ExpenseType type,
      double amount,
      DateTime date,
      ) {
    final today = DateTime.now();
    expenses.add(
      Expense(
        assetId: assetId,
        type: type,
        amount: amount,
        date: date.isAfter(today) ? today : date,
      ),
    );
  }

  static void addPolicy(InsurancePolicy policy) {
    policies.add(policy);
    final premium = policy.premiumAmount;
    if (premium != null) {
      _addLinkedExpense(
        policy.assetId,
        ExpenseType.insurancePremium,
        premium,
        policy.startDate,
      );
    }
  }

  static void addWarranty(Warranty warranty) {
    warranties.add(warranty);
    final cost = warranty.cost;
    if (cost != null) {
      _addLinkedExpense(
        warranty.assetId,
        ExpenseType.warranty,
        cost,
        warranty.startDate,
      );
    }
  }

  static void addService(ServiceRecord record) {
    services.add(record);
    final cost = record.cost;
    if (cost != null) {
      _addLinkedExpense(
        record.assetId,
        record.type == ServiceType.repair
            ? ExpenseType.repair
            : ExpenseType.maintenance,
        cost,
        record.serviceDate,
      );
    }
  }

  static List<InsurancePolicy> policiesFor(String assetId) =>
      policies.where((p) => p.assetId == assetId).toList();

  static List<Warranty> warrantiesFor(String assetId) =>
      warranties.where((w) => w.assetId == assetId).toList();

  static List<ServiceRecord> servicesFor(String assetId) =>
      services.where((s) => s.assetId == assetId).toList();

  static double tco(String assetId) => expenses
      .where((e) => e.assetId == assetId)
      .fold(0.0, (sum, e) => sum + e.amount);

  static void clear() {
    assets.clear();
    expenses.clear();
    policies.clear();
    warranties.clear();
    services.clear();
  }
}