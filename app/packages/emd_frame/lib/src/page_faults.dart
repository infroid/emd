import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

/// One page says once that something could not be loaded, however many parts of it are missing: the first part has the words and the
/// button, which tries all of them again. The others keep to a few quiet words.
class PageFaults extends StatefulWidget {
  const PageFaults({super.key, required this.child});
  final Widget child;

  /// Null in a sheet: that is a page of its own, with one part.
  static PageFaultsState? of(BuildContext context) => context.dependOnInheritedWidgetOfExactType<_FaultScope>()?.faults;

  @override
  State<PageFaults> createState() => PageFaultsState();
}

class PageFaultsState extends State<PageFaults> {
  /// Every part that loads something, from top to bottom, and how to load it again when it could not be.
  final _parts = <Object, ({VoidCallback retry, bool quiet})?>{};
  Object? _first;

  void add(Object part) => _parts[part] = null;

  void remove(Object part) {
    _parts.remove(part);
    _look();
  }

  /// [retry] is null when the part has something to show. A [quiet] one leaves the words and the button to others.
  void report(Object part, VoidCallback? retry, {bool quiet = false}) {
    _parts[part] = retry == null ? null : (retry: retry, quiet: quiet);
    _look();
  }

  /// Whether [part] is the one with the words and the button.
  bool leads(Object part) => _first == part || (_first == null && !(_parts[part]?.quiet ?? false));

  /// Whether a part has the button now, so that nothing else needs one.
  bool get hasButton => _first != null;

  void tryAgain() {
    for (final part in [..._parts.values.nonNulls]) {
      part.retry();
    }
  }

  void _look() {
    final first = _parts.entries.where((p) => p.value?.quiet == false).firstOrNull?.key;
    if (first == _first) return;
    _first = first;
    // parts report while the page is built
    SchedulerBinding.instance.addPostFrameCallback((_) => mounted ? setState(() {}) : null);
    SchedulerBinding.instance.ensureVisualUpdate();
  }

  @override
  Widget build(BuildContext context) => _FaultScope(faults: this, first: _first, child: widget.child);
}

class _FaultScope extends InheritedWidget {
  const _FaultScope({required this.faults, required this.first, required super.child});
  final PageFaultsState faults;
  final Object? first;

  @override
  bool updateShouldNotify(_FaultScope old) => old.first != first;
}
