import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';
import 'order_words.dart';

/// Pharmacies nearby, counted from home, or from here when the person allows it. Answers with the one that was picked.
class NearSheet extends ConsumerStatefulWidget {
  const NearSheet({super.key});

  @override
  ConsumerState<NearSheet> createState() => _NearSheetState();
}

class _NearSheetState extends ConsumerState<NearSheet> {
  ({double latitude, double longitude})? _here;

  Future<void> _useHere() async {
    final phone = ref.read(phoneToolsProvider);
    final place = await phone.allow(PhonePermission.location) ? await phone.whereAmI() : null;
    if (!mounted) return;
    if (place == null) return context.toast(context.words.pharmacyLocationOff, kind: ToastKind.failed);
    setState(() => _here = (latitude: place.latitude, longitude: place.longitude));
  }

  void _openMap() => ref
      .read(phoneToolsProvider)
      .showOnMap(context.words.pharmacyOnMap, latitude: _here?.latitude, longitude: _here?.longitude);

  @override
  Widget build(BuildContext context) {
    final w = context.words, near = pharmaciesProvider(_here), found = ref.watch(near);
    return EmdSheet(
      title: w.pharmacyNear,
      sub: !found.hasValue ? null : (_here == null ? w.pharmacyFromHome : w.pharmacyFromHere),
      foot: [
        EmdButton.secondary(w.pharmacyOpenMap, icon: EmdIcons.geoAlt, onPressed: _openMap),
        if (_here == null) EmdButton.quiet(w.pharmacyUseHere, onPressed: _useHere),
      ],
      children: [
        AsyncView(
          found,
          onRetry: () => ref.invalidate(near),
          refused: (code) =>
              code == 'place_unknown' ? EmdEmpty(w.pharmacyNoPlace, obj: Obj.pin, words: w.pharmacyNoPlaceWhy) : null,
          builder: (context, all) {
            final shops = all.where((p) => p.distanceMeters != null).toList();
            if (shops.isEmpty) return EmdEmpty(w.pharmacyNoneNear, obj: Obj.shop);
            return EmdSlab(children: [for (final p in shops) _row(context, p)]);
          },
        ),
      ],
    );
  }

  Widget _row(BuildContext context, Pharmacy p) => EmdRow(
    p.name,
    obj: Obj.shop,
    sub: p.branch,
    value: context.kilometres(p.distanceMeters!),
    onPressed: () => context.closeSheet(p.id),
  );
}
