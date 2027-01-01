import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/busy.dart';
import '../../shared/care_page.dart';
import '../../shared/log.dart';
import '../../shared/money_book.dart';
import '../../shared/passkey_sheet.dart';
import '../../shared/role.dart';
import 'plan_controller.dart';

/// All data of the place in files that open elsewhere. Whoever can leave dares to start.
class OwExportScreen extends ConsumerStatefulWidget {
  const OwExportScreen({super.key});

  @override
  ConsumerState<OwExportScreen> createState() => _OwExportScreenState();
}

class _OwExportScreenState extends ConsumerState<OwExportScreen> with Busy {
  static const _icons = {
    DataPart.patients: EmdIcons.people,
    DataPart.papers: EmdIcons.fileMedical,
    DataPart.money: EmdIcons.cash,
    DataPart.log: EmdIcons.clockHistory,
  };
  Set<DataPart> _parts = {DataPart.patients, DataPart.papers, DataPart.money};

  /// Everything about everybody leaves the place, so a phone that lies open is not enough.
  Future<void> _make(Firm firm) async {
    if (!await context.askPasskey() || !mounted) return;
    await attempt(
      () => ref.read(planProvider(firm).notifier).ask(_parts),
      log: (LogKind.records, context.words.logExport),
    );
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words, firm = RoleScope.of(context).firm;
    return CarePage(
      w.ownerExport,
      value: ref.watch(planProvider(firm)),
      retry: () => ref.invalidate(planProvider(firm)),
      panes: (context, plan) {
        if (plan.files != null) {
          return [
            Pane([EmdMoment(w.ownerFilesComing, obj: Obj.records, words: w.ownerFilesWhat)]),
          ];
        }
        return [
          Pane(
            [
              EmdMoment(w.ownerExportTitle, obj: Obj.records, small: true),
              const Gap(),
              EmdSlab(
                children: [
                  for (final p in DataPart.values)
                    EmdRow(
                      w.ownerDataPart(p.name),
                      icon: _icons[p],
                      sub: w.ownerDataKind(p.name),
                      many: true,
                      picked: _parts.contains(p),
                      onPressed: () =>
                          setState(() => _parts = _parts.contains(p) ? ({..._parts}..remove(p)) : {..._parts, p}),
                    ),
                ],
              ),
            ],
            foot: [
              EmdButton(
                w.ownerMakeFiles,
                icon: EmdIcons.download,
                onPressed: busy || _parts.isEmpty ? null : () => _make(firm),
              ),
            ],
          ),
        ];
      },
    );
  }
}
