enum AssetCategory {
  electronics('electronics', 'Electronics'),
  vehicle('vehicle', 'Vehicle'),
  homeAppliance('home_appliance', 'Home Appliance'),
  furniture('furniture', 'Furniture'),
  other('other', 'Other');

  const AssetCategory(this.dbValue, this.label);
  final String dbValue;
  final String label;
}

class Asset {
  const Asset({
    required this.id,
    required this.entityId,
    required this.name,
    required this.category,
    this.purchaseDate,
  });

  final String id;
  final String entityId;
  final String name;
  final AssetCategory category;
  final DateTime? purchaseDate;
}