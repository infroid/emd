import 'package:emd_data/emd_data.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

typedef DietConsent = ({bool agreed, bool busy});

/// The yes to one handover. It belongs to the list that was shown: when that is loaded again, it has to be given again.
final dietConsentProvider = NotifierProvider.autoDispose<DietConsentNotifier, DietConsent>(DietConsentNotifier.new);

class DietConsentNotifier extends Notifier<DietConsent> {
  /// Pressing again after a lost connection shares only once.
  late String _key;

  @override
  DietConsent build() {
    ref.watch(dietSharePreviewProvider);
    _key = newKey();
    return (agreed: false, busy: false);
  }

  void agree(bool yes) => state = (agreed: yes, busy: state.busy);

  /// Shares exactly what [seen] showed, then opens the partner app.
  Future<DietShare> share(DietSharePreview seen) async {
    final tools = ref.read(phoneToolsProvider);
    state = (agreed: true, busy: true);
    try {
      final done = await ref.read(medicinesRepository).shareForDiet(seen, key: _key);
      await tools.openPage(Uri.parse(done.openUrl));
      return done;
    } on Refused catch (e) {
      if (e.code == 'details_changed' && ref.mounted) ref.invalidate(dietSharePreviewProvider);
      rethrow;
    } finally {
      if (ref.mounted) state = (agreed: state.agreed, busy: false);
    }
  }
}
