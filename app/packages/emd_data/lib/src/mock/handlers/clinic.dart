import '../mock_server.dart';
import 'clinic/day.dart';
import 'clinic/draft.dart';
import 'clinic/follow_ups.dart';
import 'clinic/my_code.dart';
import 'clinic/my_visits.dart';
import 'clinic/visit.dart';
import 'clinic/web_page.dart';

/// The one clinic of the samples. Any other id belongs to a clinic where the person does not work.
const _clinicId = 'nair-family-clinic';

/// The clinic with its day, its visits and its follow-ups, and the patient's side of a visit.
final Map<String, Handler> clinicHandlers = {
  for (final MapEntry(key: id, value: handler) in {
    ...dayHandlers,
    ...visitHandlers,
    ...draftHandlers,
    ...followUpHandlers,
  }.entries)
    id: (c) => c.path['clinicId'] == _clinicId ? handler(c) : throw const No.notFound('clinic_not_found'),
  ...myCodeHandlers,
  ...myVisitHandlers,
  ...webPageHandlers,
};
