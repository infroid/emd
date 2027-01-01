import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';
import '../../../shared/busy.dart';
import '../../../shared/money_book.dart';
import '../../../shared/role.dart';
import '../setup_controller.dart';

/// One step of the set-up. The same page is used later from the settings of a clinic, then with what the clinic has now.
class StepPage extends ConsumerStatefulWidget {
  const StepPage(
    this.step, {
    super.key,
    required this.title,
    required this.children,
    required this.save,
    this.ready = _always,
    this.button,
    this.also,
  });
  final SetupStep step;
  final String title;
  final List<Widget> Function(BuildContext context, ClinicSetup now, void Function(ClinicSetup next) set) children;

  /// Whether enough is filled in.
  final bool Function(ClinicSetup now) ready;
  final ClinicSetup Function(ClinicSetup saved, ClinicSetup draft) save;
  final String? button;

  /// Saved together with the step, in another place.
  final Future<void> Function()? also;

  static bool _always(ClinicSetup _) => true;

  @override
  ConsumerState<StepPage> createState() => _StepPageState();
}

class _StepPageState extends ConsumerState<StepPage> with Busy {
  ClinicSetup? _draft;

  Future<void> _save(ClinicSetup draft) async {
    final role = RoleScope.of(context), keeper = ref.read(setupProvider(role.firm).notifier);
    final ok = await attempt(() async {
      await widget.also?.call();
      await keeper.finish(widget.step, (saved) => widget.save(saved, draft), isNew: role == StaffRole.door);
    });
    if (!ok) return;
    if (!mounted) return;
    context.toast(context.words.saved);
    context.back<void>();
  }

  @override
  Widget build(BuildContext context) {
    final role = RoleScope.of(context), loaded = ref.watch(setupProvider(role.firm));
    final draft = _draft ?? draftOf(loaded.value, role.firm, isNew: role == StaffRole.door);
    return EmdPage(
      head: EmdHead(widget.title, leading: const BackKey()),
      foot: EmdFoot(
        children: [
          EmdButton(
            widget.button ?? context.words.save,
            onPressed: busy || !loaded.hasValue || !widget.ready(draft) ? null : () => _save(draft),
          ),
        ],
      ),
      children: [
        AsyncView(
          loaded,
          onRetry: () => ref.invalidate(setupProvider(role.firm)),
          builder: (context, _) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: widget.children(context, draft, (next) => setState(() => _draft = next)),
          ),
        ),
      ],
    );
  }
}
