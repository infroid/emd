import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../shared/money_book.dart';
import '../../shared/sample_desk.dart';

/// How often the web page was used this month.
typedef SiteVisits = ({int opened, int tapped, int booked});

/// The web page of a clinic or a hospital.
@immutable
class ClinicSite {
  const ClinicSite({this.live = true, this.badWord, this.month});
  final bool live;

  /// A word in the text that has to go. Null: the text is fine.
  final String? badWord;

  /// Null: nobody has opened it yet.
  final SiteVisits? month;
}

final siteProvider = AsyncNotifierProvider.family<SiteKeeper, ClinicSite, Firm>(SiteKeeper.new);

class SiteKeeper extends SampleDesk<ClinicSite> {
  SiteKeeper(this.firm);
  final Firm firm;

  @override
  ClinicSite filled() => const ClinicSite(badWord: 'best', month: (opened: 412, tapped: 96, booked: 61));
  @override
  ClinicSite empty() => const ClinicSite();

  Future<void> turn({required bool on}) => change((s) => ClinicSite(live: on, badWord: s.badWord, month: s.month));
  Future<void> fixWord() => change((s) => ClinicSite(live: s.live, month: s.month));
}
