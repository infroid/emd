import 'dart:async';

import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/phone_number.dart';
import 'widgets/abha_words.dart';
import 'widgets/address_sheet.dart';
import 'widgets/hand_over_card.dart';
import 'widgets/leave_abha.dart';
import 'widgets/mobile_sheet.dart';
import 'widgets/only_here.dart';
import 'widgets/with_abha.dart';

/// What ABDM knows about the person, and what can be changed.
class AbhaProfileScreen extends ConsumerWidget {
  const AbhaProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words, hasOne = ref.watch(abhaProvider).value?.account != null;
    return EmdPage(
      head: EmdHead(
        w.abhaProfile,
        leading: const BackKey(),
        trailing: [
          if (hasOne)
            Builder(
              builder: (key) => EmdKey(EmdIcons.threeDots, label: w.abhaMore, onPressed: () => _more(key, ref)),
            ),
        ],
      ),
      children: [WithAbha((_, account) => _Profile(account))],
    );
  }

  void _more(BuildContext key, WidgetRef ref) {
    final w = key.words;
    showEmdMenu(
      key,
      close: FrameWords.of(key).close,
      items: [
        MenuItem(w.abhaSeeCard, icon: EmdIcons.personVcard, onPressed: () => key.open('abhaCard')),
        MenuItem(w.abhaDownload, icon: EmdIcons.download, onPressed: () => unawaited(handOverCard(key, ref))),
        MenuItem(w.abhaSwitchAddress, icon: EmdIcons.at, onPressed: () => unawaited(_switchAddress(key))),
      ],
    );
  }

  Future<void> _switchAddress(BuildContext context) async {
    final done = await context.sheet<bool>((_) => const AddressSheet()) ?? false;
    if (done && context.mounted) context.toast(context.words.abhaSwitched, icon: EmdIcons.at);
  }
}

class _Profile extends ConsumerWidget {
  const _Profile(this.account);
  final AbhaAccount account;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words, a = account;
    return HiddenNumbers(
      (context, shown, flip) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          EmdWho(initials: initialsOf(a.name), name: a.name, pic: pictureOf(a.name), sub: a.address),
          ShowNumber(shown: shown, onPressed: flip, many: true),
          const Gap(),
          if (a.status == AbhaStatus.deactivated) ...[const PausedNote(), const Gap()],
          EmdSlab(
            children: [
              EmdRow(
                w.abhaTitle,
                obj: Obj.abha,
                sub: shown ? a.number : lastFour(a.number),
                say: shown ? w.abhaNumberSay(a.number) : w.abhaNumberEnds(endOf(a.number)),
                onPressed: () => context.open('abhaCard'),
              ),
              EmdRow(
                w.abhaMobile,
                obj: Obj.mobile,
                sub: shown ? sayNumber(a.mobile) : lastFour(a.mobile),
                say: shown ? w.abhaMobileSay(sayNumber(a.mobile)) : w.abhaMobileEnds(endOf(a.mobile)),
                onPressed: () => changeAbhaMobile(context, ref),
              ),
              EmdRow(
                w.abhaLinkNew,
                obj: Obj.records,
                sub: w.abhaLinkNewSub,
                end: _LinkNewRecords(on: a.linkNewRecords),
              ),
              EmdRow(w.abhaLeave, obj: Obj.bin, onPressed: () => leaveAbha(context, ref)),
            ],
          ),
          const Gap(),
          EmdMore(
            w.abhaDetails,
            children: [
              EmdFactLines([
                FactLine(w.abhaBorn, context.say.date(a.birthDate, year: true)),
                FactLine(w.abhaGenderName, w.abhaGender(a.gender.name)),
                FactLine(w.abhaState, w.abhaStateName(a.homeState.split('-').last)),
              ]),
              const Gap(),
              Words.small(w.abhaLinkNewWhy),
            ],
          ),
        ],
      ),
    );
  }
}

/// New records of linked hospitals and labs come in by themselves. The switch only moves for good once the server said yes.
class _LinkNewRecords extends ConsumerStatefulWidget {
  const _LinkNewRecords({required this.on});
  final bool on;

  @override
  ConsumerState<_LinkNewRecords> createState() => _LinkNewRecordsState();
}

class _LinkNewRecordsState extends ConsumerState<_LinkNewRecords> {
  /// What was asked for, until it holds.
  bool? _wanted;

  @override
  void didUpdateWidget(_LinkNewRecords old) {
    super.didUpdateWidget(old);
    if (widget.on == _wanted) _wanted = null;
  }

  Future<void> _set(bool on) async {
    setState(() => _wanted = on);
    try {
      await ref.read(abhaRepository).update(linkNewRecords: on);
    } on Failure catch (e) {
      if (!mounted) return;
      setState(() => _wanted = null);
      context.toastFailure(e, refused: (code) => code == 'abha_deactivated' ? context.words.abhaPaused : null);
    }
  }

  @override
  Widget build(BuildContext context) => EmdSwitch(
    on: _wanted ?? widget.on,
    onChanged: _wanted == null ? _set : null,
    label: context.words.abhaLinkNewSay,
  );
}
