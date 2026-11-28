import '../../../core/errors/failure.dart';
import '../domain/agency_application.dart';

/// Agencies ship in a later phase. Until then submitting reports "not available"
/// instead of pretending the request was sent.
class PendingAgencyRepository implements AgencyRepository {
  const PendingAgencyRepository();

  @override
  Future<void> apply(AgencyApplication application) async {
    throw const NotAvailableFailure('Agencies are not available yet');
  }
}
