enum ServiceType {
  repair('repair', 'Repair'),
  maintenance('maintenance', 'Maintenance');

  const ServiceType(this.dbValue, this.label);
  final String dbValue;
  final String label;
}

class ServiceRecord {
  const ServiceRecord({
    required this.assetId,
    required this.type,
    required this.serviceDate,
    this.provider,
    this.description,
    this.nextDueDate,
    this.cost,
  });

  final String assetId;
  final ServiceType type;
  final DateTime serviceDate;
  final String? provider;
  final String? description;
  final DateTime? nextDueDate;
  final double? cost;
}
