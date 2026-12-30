enum WarrantyType {
  manufacturer('manufacturer', 'Manufacturer'),
  extended('extended', 'Extended');

  const WarrantyType(this.dbValue, this.label);
  final String dbValue;
  final String label;
}

class Warranty {
  const Warranty({
    required this.assetId,
    required this.type,
    required this.startDate,
    required this.expiryDate,
    this.provider,
    this.cost,
  });

  final String assetId;
  final WarrantyType type;
  final DateTime startDate;
  final DateTime expiryDate;
  final String? provider;
  final double? cost;
}
