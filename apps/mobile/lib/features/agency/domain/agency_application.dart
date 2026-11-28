/// A host's request to join an agency.
class AgencyApplication {
  const AgencyApplication({required this.agencyId, required this.about});

  final String agencyId;
  final String about;

  bool get isValid => RegExp(r'^\d{4,12}$').hasMatch(agencyId.trim()) && about.trim().isNotEmpty;
}

abstract interface class AgencyRepository {
  /// Throws a `Failure` when the request cannot be submitted.
  Future<void> apply(AgencyApplication application);
}
