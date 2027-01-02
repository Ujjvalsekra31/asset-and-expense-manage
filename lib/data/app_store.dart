import '../models/asset.dart';
import '../models/entity.dart';
import '../models/expense.dart';
import '../models/insurance.dart';
import '../models/service_record.dart';
import '../models/warranty.dart';

// Temporary in-memory data. Supabase calls will replace this.
class AppStore {
  static final List<Entity> entities = _defaultEntities();
  static String selectedEntityId = 'e1';

  static final List<Asset> _assets = [];
  static final List<Expense> _expenses = [];
  static final List<InsurancePolicy> _policies = [];
  static final List<Warranty> _warranties = [];
  static final List<ServiceRecord> _services = [];

  // Insurance, warranty or service record -> the expense made for it.
  static final Map<Object, Expense> _linked = {};

  static List<Entity> _defaultEntities() => [
    Entity(id: 'e1', name: 'Home'),
    Entity(id: 'e2', name: 'Office'),
    Entity(id: 'e3', name: 'Entity 3'),
    Entity(id: 'e4', name: 'Entity 4'),
    Entity(id: 'e5', name: 'Entity 5'),
  ];

  static String _newId() => DateTime.now().microsecondsSinceEpoch.toString();

  // Screens see only the selected entity's data.
  static List<Asset> get assets =>
      _assets.where((a) => a.entityId == selectedEntityId).toList();

  static Set<String> get _assetIds => {for (final a in assets) a.id};

  static List<Expense> get expenses {
    final ids = _assetIds;
    return _expenses.where((e) => ids.contains(e.assetId)).toList();
  }

  static List<InsurancePolicy> get policies {
    final ids = _assetIds;
    return _policies.where((p) => ids.contains(p.assetId)).toList();
  }

  static List<Warranty> get warranties {
    final ids = _assetIds;
    return _warranties.where((w) => ids.contains(w.assetId)).toList();
  }

  static List<ServiceRecord> get services {
    final ids = _assetIds;
    return _services.where((s) => ids.contains(s.assetId)).toList();
  }

  static Entity get selectedEntity =>
      entities.firstWhere((e) => e.id == selectedEntityId);

  static int assetCount(String entityId) =>
      _assets.where((a) => a.entityId == entityId).length;

  static bool nameTaken(String name, {String? exceptId}) => entities.any(
        (e) => e.id != exceptId && e.name.toLowerCase() == name.toLowerCase(),
  );

  static void addEntity(String name) =>
      entities.add(Entity(id: _newId(), name: name));

  // Only an empty entity can be deleted.
  static bool deleteEntity(String id) {
    if (assetCount(id) > 0) return false;
    entities.removeWhere((e) => e.id == id);
    return true;
  }

  static void createAsset({
    required String name,
    required AssetCategory category,
    DateTime? date,
    double? price,
  }) {
    final id = _newId();
    _assets.add(
      Asset(
        id: id,
        entityId: selectedEntityId,
        name: name,
        category: category,
        purchaseDate: date,
      ),
    );
    if (price != null) {
      _expenses.add(
        Expense(
          assetId: id,
          type: ExpenseType.purchase,
          amount: price,
          date: date ?? DateTime.now(),
        ),
      );
    }
  }

  static Asset updateAsset(
      Asset old, {
        required String name,
        required AssetCategory category,
        DateTime? date,
      }) {
    final updated = Asset(
      id: old.id,
      entityId: old.entityId,
      name: name,
      category: category,
      purchaseDate: date,
    );
    _assets[_assets.indexWhere((a) => a.id == old.id)] = updated;

    // Keep the purchase expense on the same date as the asset.
    if (date != null) {
      final i = _expenses.indexWhere(
            (e) => e.assetId == old.id && e.type == ExpenseType.purchase,
      );
      if (i != -1) {
        _expenses[i] = Expense(
          assetId: old.id,
          type: ExpenseType.purchase,
          amount: _expenses[i].amount,
          date: date,
        );
      }
    }
    return updated;
  }

  // Removes the asset and everything linked to it.
  static void deleteAsset(String id) {
    _assets.removeWhere((a) => a.id == id);
    _expenses.removeWhere((e) => e.assetId == id);
    _policies.removeWhere((p) => p.assetId == id);
    _warranties.removeWhere((w) => w.assetId == id);
    _services.removeWhere((s) => s.assetId == id);
    _linked.removeWhere((_, e) => e.assetId == id);
  }

  static void addExpense(Expense expense) => _expenses.add(expense);

  static void updateExpense(Expense old, Expense updated) {
    _expenses[_expenses.indexOf(old)] = updated;
    for (final record in _linked.keys.toList()) {
      if (_linked[record] == old) _linked[record] = updated;
    }

    // Keep the asset's purchase date the same as its purchase expense.
    if (updated.type != ExpenseType.purchase) return;
    final i = _assets.indexWhere((a) => a.id == updated.assetId);
    final asset = _assets[i];
    if (asset.purchaseDate == null) return;
    _assets[i] = Asset(
      id: asset.id,
      entityId: asset.entityId,
      name: asset.name,
      category: asset.category,
      purchaseDate: updated.date,
    );
  }

  static void deleteExpense(Expense expense) {
    _expenses.remove(expense);
    _linked.removeWhere((_, e) => e == expense);
  }

  // The design allows only one purchase expense per asset.
  static bool hasPurchase(String assetId, {Expense? except}) => _expenses.any(
        (e) =>
    e != except &&
        e.assetId == assetId &&
        e.type == ExpenseType.purchase,
  );

  // Amount currently paid for a record, if it has an expense.
  static double? linkedAmount(Object record) => _linked[record]?.amount;

  // Adds, changes or removes the expense of a record.
  // A future date counts as today.
  static void _syncLinked(
      Object? old,
      Object record,
      String assetId,
      ExpenseType type,
      double? amount,
      DateTime date,
      ) {
    final previous = old == null ? null : _linked.remove(old);
    final index = previous == null ? -1 : _expenses.indexOf(previous);
    if (amount == null) {
      if (index != -1) _expenses.removeAt(index);
      return;
    }
    final today = DateTime.now();
    final expense = Expense(
      assetId: assetId,
      type: type,
      amount: amount,
      date: date.isAfter(today) ? today : date,
    );
    if (index == -1) {
      _expenses.add(expense);
    } else {
      _expenses[index] = expense;
    }
    _linked[record] = expense;
  }

  static void _removeLinked(Object record) {
    final expense = _linked.remove(record);
    if (expense != null) _expenses.remove(expense);
  }

  static void addPolicy(InsurancePolicy policy) {
    _policies.add(policy);
    _syncPolicy(null, policy);
  }

  static void updatePolicy(InsurancePolicy old, InsurancePolicy policy) {
    _policies[_policies.indexOf(old)] = policy;
    _syncPolicy(old, policy);
  }

  static void deletePolicy(InsurancePolicy policy) {
    _policies.remove(policy);
    _removeLinked(policy);
  }

  static void _syncPolicy(InsurancePolicy? old, InsurancePolicy policy) =>
      _syncLinked(
        old,
        policy,
        policy.assetId,
        ExpenseType.insurancePremium,
        policy.premiumAmount,
        policy.startDate,
      );

  static void addWarranty(Warranty warranty) {
    _warranties.add(warranty);
    _syncWarranty(null, warranty);
  }

  static void updateWarranty(Warranty old, Warranty warranty) {
    _warranties[_warranties.indexOf(old)] = warranty;
    _syncWarranty(old, warranty);
  }

  static void deleteWarranty(Warranty warranty) {
    _warranties.remove(warranty);
    _removeLinked(warranty);
  }

  static void _syncWarranty(Warranty? old, Warranty warranty) => _syncLinked(
    old,
    warranty,
    warranty.assetId,
    ExpenseType.warranty,
    warranty.cost,
    warranty.startDate,
  );

  static void addService(ServiceRecord record) {
    _services.add(record);
    _syncService(null, record);
  }

  static void updateService(ServiceRecord old, ServiceRecord record) {
    _services[_services.indexOf(old)] = record;
    _syncService(old, record);
  }

  static void deleteService(ServiceRecord record) {
    _services.remove(record);
    _removeLinked(record);
  }

  static void _syncService(ServiceRecord? old, ServiceRecord record) =>
      _syncLinked(
        old,
        record,
        record.assetId,
        record.type == ServiceType.repair
            ? ExpenseType.repair
            : ExpenseType.maintenance,
        record.cost,
        record.serviceDate,
      );

  static List<InsurancePolicy> policiesFor(String assetId) =>
      _policies.where((p) => p.assetId == assetId).toList();

  static List<Warranty> warrantiesFor(String assetId) =>
      _warranties.where((w) => w.assetId == assetId).toList();

  static List<ServiceRecord> servicesFor(String assetId) =>
      _services.where((s) => s.assetId == assetId).toList();

  static double tco(String assetId) => _expenses
      .where((e) => e.assetId == assetId)
      .fold(0.0, (sum, e) => sum + e.amount);

  static void clear() {
    entities
      ..clear()
      ..addAll(_defaultEntities());
    selectedEntityId = 'e1';
    _assets.clear();
    _expenses.clear();
    _policies.clear();
    _warranties.clear();
    _services.clear();
    _linked.clear();
  }
}