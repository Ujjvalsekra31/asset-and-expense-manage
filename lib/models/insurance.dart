class InsurancePolicy {
  const InsurancePolicy({
    required this.id,
    required this.assetId,
    required this.provider,
    required this.policyNumber,
    required this.startDate,
    required this.expiryDate,
    this.premiumAmount,
  });

  final String id;
  final String assetId;
  final String provider;
  final String policyNumber;
  final DateTime startDate;
  final DateTime expiryDate;
  final double? premiumAmount;
}
