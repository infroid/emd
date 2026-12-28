import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';
import '../location_controller.dart';

/// Opens the switch that is off, or else the sheet that lets contacts see where the person is, without an SOS.
Future<void> openLocation(BuildContext context, WidgetRef ref) async {
  if (ref.read(openShareProvider) == null) {
    if (ref.read(placeProvider) != Place.offInPrivacy) await ref.read(locationAllowedProvider.notifier).ask();
    if (!context.mounted) return;
    final place = ref.read(placeProvider);
    if (place == Place.offInPrivacy) return context.open('privacy');
    if (place == Place.refused) return ref.read(phoneToolsProvider).openPhoneSettings();
  }
  await context.sheet<void>((_) => const LocationSheet());
}

/// Who can see it, and until when. While it is shared: the same, and a way to stop.
class LocationSheet extends ConsumerWidget {
  const LocationSheet({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final share = ref.watch(openShareProvider);
    return share == null ? const _Choose() : _Shared(share);
  }
}

class _Choose extends ConsumerStatefulWidget {
  const _Choose();

  @override
  ConsumerState<_Choose> createState() => _ChooseState();
}

class _ChooseState extends ConsumerState<_Choose> {
  /// One key for this sheet, so that a second press shares it once.
  final _key = newKey();
  Set<String>? _chosen;
  var _hours = 1, _busy = false;

  Future<void> _share(Set<String> ids) async {
    setState(() => _busy = true);
    final location = await ref.read(whereabouts).now();
    if (!mounted) return;
    try {
      if (location == null) {
        context.toast(context.words.emergencyNoPlace, kind: ToastKind.failed, icon: EmdIcons.geoAlt);
        return;
      }
      final share = await ref
          .read(emergencyRepository)
          .shareLocation(contactIds: [...ids], location: location, endsAt: _end, key: _key);
      if (!mounted) return;
      context.toast(context.words.emergencySharedUntil(context.say.time(share.endsAt ?? _end)), icon: EmdIcons.geoAlt);
      context.closeSheet<void>();
    } on Failure catch (e) {
      if (mounted) context.toastFailure(e);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  DateTime get _end => ref.read(clockProvider).now().add(Duration(hours: _hours));

  @override
  Widget build(BuildContext context) {
    final w = context.words, contacts = ref.watch(contactsProvider);
    final chosen = _chosen ?? {...?contacts.value?.take(1).map((c) => c.id)};
    return EmdSheet(
      title: w.emergencyShareTitle,
      sub: w.emergencyShareSub,
      foot: [
        EmdButton(
          _busy ? w.emergencySharing : w.emergencyShareUntil(context.say.time(_end)),
          onPressed: chosen.isEmpty || _busy ? null : () => _share(chosen),
        ),
        if (usesMock) Words.small(w.emergencyDemo, center: true),
      ],
      children: [
        AsyncView(
          contacts,
          onRetry: () => ref.invalidate(contactsProvider),
          builder: (context, all) => all.isEmpty
              ? EmdEmpty(
                  w.emergencyNoContacts,
                  obj: Obj.people,
                  action: w.emergencyAddContact,
                  onAction: () => context.open('addContact'),
                )
              : EmdSlab(label: w.emergencyShareWith, children: [for (final c in all) _person(c, chosen)]),
        ),
        const Gap(),
        EmdSeg(
          label: w.emergencyHowLong,
          options: [
            for (final h in const [1, 4, 8]) (h, w.emergencyHours(h)),
          ],
          chosen: _hours,
          onChanged: (h) => setState(() => _hours = h),
        ),
      ],
    );
  }

  Widget _person(Contact c, Set<String> chosen) => EmdRow(
    c.name,
    lead: EmdAvatar(initialsOf(c.name), pic: pictureOf(c.name)),
    picked: chosen.contains(c.id),
    many: true,
    onPressed: () => setState(() => _chosen = {...chosen}..toggle(c.id)),
  );
}

class _Shared extends ConsumerWidget {
  const _Shared(this.share);
  final EmergencyRequest share;

  Future<void> _stop(BuildContext context, WidgetRef ref) async {
    try {
      await ref.read(emergencyRepository).endShare(share.id);
      if (!context.mounted) return;
      context.toast(context.words.emergencyShareStopped, icon: EmdIcons.geoAlt);
      context.closeSheet<void>();
    } on Failure catch (e) {
      if (context.mounted) context.toastFailure(e);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words;
    return EmdSheet(
      title: w.emergencySharedTitle,
      sub: w.emergencyTheySeeUntil(context.say.dayTime(share.endsAt!)),
      foot: [EmdButton.danger(w.emergencyStopSharing, onPressed: () => _stop(context, ref))],
      children: [
        for (final c in share.contacts) EmdRow(c.name, lead: EmdAvatar(initialsOf(c.name), pic: pictureOf(c.name))),
        if (usesMock) Words.small(w.emergencyDemo, center: true),
      ],
    );
  }
}

extension on Set<String> {
  void toggle(String id) => contains(id) ? remove(id) : add(id);
}
