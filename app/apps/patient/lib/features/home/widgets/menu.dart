import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';
import '../../../shared/features.dart';
import '../home_controller.dart';

/// Every part of the app, the most used first, so that nobody misses one.
class Menu extends ConsumerWidget {
  const Menu({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) =>
      EmdKeys(least: 72, [for (final f in ref.watch(menuProvider)) _key(context, f)]);
}

/// The ways in without words, where nothing was typed yet: the six that this person uses most.
class Browse extends ConsumerWidget {
  const Browse({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) =>
      EmdKeys.big([for (final f in ref.watch(menuProvider).take(6)) _key(context, f)]);
}

KeyItem _key(BuildContext context, Feature f) =>
    KeyItem(f.name(context.words), obj: f.obj, onPressed: () => context.openFeature(f));
