import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/older.dart';
import 'incidents_controller.dart';
import 'widgets/request_words.dart';

/// Every SOS, test and shared position. In the mock what the person tried stands apart from the samples.
class IncidentsScreen extends ConsumerWidget {
  const IncidentsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words, listed = ref.watch(emergencyRequestsProvider), own = ref.watch(ownRequestsProvider);
    return EmdPage(
      head: EmdHead(w.emergencyPast, leading: const BackKey()),
      foot: EmdFoot(note: w.emergencyNobodyIsTold, children: const [_TestButton()]),
      children: [
        if (own.isNotEmpty) ...[
          if (usesMock) EmdSection(w.emergencyTried, first: true),
          _Slab(own, what: usesMock ? w.emergencyTried : null),
          const Gap(),
        ],
        AsyncView(
          listed,
          onRetry: () => ref.invalidate(emergencyRequestsProvider),
          builder: (context, page) {
            final samples = page.items.where(isSample).toList();
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (samples.isNotEmpty) ...[
                  EmdSection(w.emergencySamples, first: own.isEmpty),
                  _Slab(samples, what: w.emergencySamples),
                  const Gap(),
                  Words.small(w.emergencyNobodyWasTold, center: true),
                ] else if (own.isEmpty)
                  EmdEmpty(w.emergencyNoRequests, obj: Obj.sos, words: w.emergencyNoRequestsSub),
                if (page.next != null) Older(ref.read(emergencyRequestsProvider.notifier).more),
              ],
            );
          },
        ),
      ],
    );
  }
}

class _Slab extends StatelessWidget {
  const _Slab(this.all, {this.what});
  final List<EmergencyRequest> all;

  /// A screen reader hears with each row that it is only a sample or a try.
  final String? what;

  @override
  Widget build(BuildContext context) => EmdSlab(children: [for (final r in all) _row(context, r)]);

  Widget _row(BuildContext context, EmergencyRequest r) {
    final time = context.say.time(r.startedAt), status = context.statusOf(r), kind = context.kindOf(r);
    return EmdRow(
      kind,
      obj: requestObj(r),
      sub: [time, ?status?.toLowerCase()].join(', '),
      end: context.leafFor(r.startedAt),
      say: [?what, kind, context.say.dayTime(r.startedAt), ?r.answer?.service, ?status].join(', '),
      onPressed: () => context.open('incidentDetail', {'id': r.id}),
    );
  }
}

class _TestButton extends ConsumerStatefulWidget {
  const _TestButton();

  @override
  ConsumerState<_TestButton> createState() => _TestButtonState();
}

class _TestButtonState extends ConsumerState<_TestButton> {
  var _busy = false;

  Future<void> _run() async {
    setState(() => _busy = true);
    try {
      await ref.read(emergencyRepository).runTest();
      if (mounted) context.toast(context.words.emergencyTestSaved);
    } on Failure catch (e) {
      if (mounted) context.toastFailure(e);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) =>
      EmdButton.secondary(context.words.emergencyRunTest, onPressed: _busy ? null : _run);
}
