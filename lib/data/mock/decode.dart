import 'package:nimbus/data/models/models.dart';

Checkin decode(String payload, String id, DateTime now, String code) {
  final link = Uri.tryParse(payload);
  if (link == null || link.scheme != 'nimbus' || link.host != 'checkin') {
    return Checkin.invalid;
  }
  final query = link.queryParameters;
  final issued = int.tryParse(query['t'] ?? '');
  if (issued == null || query['c'] == null || query['e'] == null) {
    return Checkin.invalid;
  }
  if (id != query['e']) return Checkin.wrongEvent;
  final age = now.millisecondsSinceEpoch ~/ 1000 - issued;
  if (age < 0 || age >= 30 || code != query['c']) return Checkin.expired;
  return Checkin.success;
}
