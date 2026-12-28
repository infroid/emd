import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';

import '../../../app/words.dart';

/// For a link that leads to no visit. Null for any other refusal.
Widget? noVisit(BuildContext context, String code) => code == 'visit_not_found'
    ? EmdEmpty(context.words.linkPagesNoVisit, obj: Obj.lock, words: context.words.linkPagesNoVisitNote)
    : null;
