import 'package:emd_frame/emd_frame.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The language a patient chose on one of the pages behind their link. It holds for all of them, and not for the clinic.
final patientLanguageProvider = NotifierProvider<PatientLanguage, String?>(PatientLanguage.new);

class PatientLanguage extends Notifier<String?> {
  @override
  String? build() => null;
  void choose(String language) => state = language;
}

/// A page for a patient, with the key that switches between English and Hindi.
class PatientPage extends ConsumerWidget {
  const PatientPage(this.builder, {super.key});
  final Widget Function(BuildContext context, Widget languageKey) builder;

  @override
  Widget build(BuildContext context, WidgetRef ref) => ReadInEither(
    builder,
    start: ref.watch(patientLanguageProvider),
    onChanged: ref.read(patientLanguageProvider.notifier).choose,
  );
}

extension BackToVisit on BuildContext {
  /// Back to the page of the visit. A patient comes through a link, so there may be nothing below, and the clinic is no place for them.
  void backToVisit(String visitId) => Navigator.canPop(this) ? back<void>() : swap('pxVisit', {'id': visitId});
}
