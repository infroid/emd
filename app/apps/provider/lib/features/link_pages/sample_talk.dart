import 'dart:async';

import 'package:emd_data/emd_data.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// A made-up chat that a clinic can try out. It walks through the answers of the sample, and nothing in it is sent.
final sampleTalkProvider = NotifierProvider.autoDispose
    .family<SampleTalk, AsyncValue<List<SampleChatMessage>>, SampleChatKind>(SampleTalk.new);

class SampleTalk extends Notifier<AsyncValue<List<SampleChatMessage>>> {
  SampleTalk(this.kind);
  final SampleChatKind kind;

  static const _clinicWaits = Duration(milliseconds: 700), _doctorWaits = Duration(milliseconds: 1500);
  final _timers = <Timer>[];

  /// What the clinic answers to words that were typed instead of a button: the way to help comes with it.
  SampleChatMessage? _received;

  @override
  AsyncValue<List<SampleChatMessage>> build() {
    ref.onDispose(() {
      for (final t in _timers) {
        t.cancel();
      }
    });
    final chat = ref.watch(sampleChatProvider(kind));
    if (kind == SampleChatKind.followUp) {
      _received = chat.value?.messages.last.choices?.first.then
          .where((m) => m.sender == ClinicMessageSender.clinic)
          .firstOrNull;
    }
    return chat.whenData((c) => c.messages);
  }

  /// A set of buttons works once. The patient's own line comes at once, the answers after a moment.
  void answer(SampleChatMessage asked, SampleChatChoice choice) {
    state = AsyncData([
      for (final m in state.requireValue) identical(m, asked) ? _said(m.sender, m.text, m.sentAt) : m,
    ]);
    var wait = Duration.zero;
    for (final m in choice.then) {
      wait += switch (m.sender) {
        ClinicMessageSender.patient => Duration.zero,
        ClinicMessageSender.clinic => _clinicWaits,
        ClinicMessageSender.doctor => _doctorWaits,
      };
      _later(wait, m);
    }
  }

  void write(String text) {
    final at = state.requireValue.last.sentAt;
    _add(_said(ClinicMessageSender.patient, text, at));
    if (_received case final m?) _later(_clinicWaits, _said(m.sender, m.text, at));
  }

  void _later(Duration wait, SampleChatMessage message) {
    if (wait == Duration.zero) return _add(message);
    _timers.add(Timer(wait, () => _add(message)));
  }

  void _add(SampleChatMessage message) => state = AsyncData([...state.requireValue, message]);

  static SampleChatMessage _said(ClinicMessageSender sender, String text, DateTime at) =>
      SampleChatMessage(sender: sender, text: text, sentAt: at);
}
