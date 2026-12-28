import 'dart:async';

import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';

/// Choosing an ABHA address: a field, whether it is free, and free ones to take. The page or the sheet around it comes from [builder].
class AddressForm extends ConsumerStatefulWidget {
  const AddressForm({super.key, this.checkId, required this.action, required this.save, required this.builder});

  /// Proves who asks, as long as there is no ABHA.
  final String? checkId;

  /// What the button says.
  final String action;

  /// Closes the page or the sheet itself. It may throw a [Failure].
  final Future<void> Function(String address) save;
  final Widget Function(BuildContext context, Widget fields, Widget button, String address) builder;

  @override
  ConsumerState<AddressForm> createState() => _AddressFormState();
}

class _AddressFormState extends ConsumerState<AddressForm> {
  static const _end = '@abdm';
  final _typed = TextEditingController();
  Timer? _pause;

  /// What the server was asked about, once the person stopped typing.
  String? _asked;

  /// What the server refused although it was free a moment ago.
  final _taken = <String>{};
  var _tried = false, _busy = false, _touched = false;

  String get _address => '${_typed.text}$_end';
  bool get _fits => _typed.text.length >= 3;

  FutureProvider<AbhaAddressOptions> _options([String? wanted]) =>
      abhaAddressOptionsProvider((wanted: wanted, checkId: widget.checkId));

  @override
  void initState() {
    super.initState();
    ref.listenManual(_options(), fireImmediately: true, (_, options) {
      // the first free one stands in the field until the person writes their own
      final first = options.value?.suggestions.firstOrNull;
      if (!_touched && first != null) setState(() => _typed.text = _nameOf(first));
    });
  }

  @override
  void dispose() {
    _pause?.cancel();
    _typed.dispose();
    super.dispose();
  }

  void _type() {
    _pause?.cancel();
    _pause = Timer(const Duration(milliseconds: 400), () => setState(() => _asked = _fits ? _address : null));
    setState(() => _touched = true);
  }

  void _take(String address) {
    _pause?.cancel();
    setState(() {
      _touched = true;
      _typed.text = _nameOf(address);
    });
  }

  String _nameOf(String address) => address.replaceFirst(_end, '');

  Future<void> _save() async {
    if (!_fits || _taken.contains(_address)) return setState(() => _tried = true);
    final wanted = _address;
    setState(() => _busy = true);
    try {
      await widget.save(wanted);
    } on Failure catch (e) {
      if (!mounted) return;
      if (e case Refused(code: 'address_taken')) {
        _taken.add(wanted);
      } else {
        context.toastFailure(e, refused: _refusal);
      }
    }
    if (mounted) setState(() => _busy = false);
  }

  String? _refusal(String code) => switch (code) {
    'address_invalid' => context.words.abhaAddressWrong,
    'check_not_verified' => context.words.abhaCheckOver,
    'abha_deactivated' => context.words.abhaPaused,
    _ => null,
  };

  @override
  Widget build(BuildContext context) {
    final w = context.words, offers = ref.watch(_options()).value?.suggestions ?? const <String>[];
    final (help, error) = _state(w, offers);
    return widget.builder(
      context,
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          EmdField(
            w.abhaAddressField,
            controller: _typed,
            nameHidden: true,
            help: help,
            error: error,
            formatters: [_Small(), FilteringTextInputFormatter.allow(RegExp('[a-z0-9.]'))],
            onChanged: (_) => _type(),
          ),
          if (offers.isNotEmpty) ...[
            const Gap(),
            EmdPills<String>(
              label: w.abhaAddressOffers,
              options: [for (final address in offers) (address, _nameOf(address))],
              chosen: {_address},
              onChanged: _take,
            ),
          ],
        ],
      ),
      _busy ? EmdWait(w.abhaSaving) : EmdButton(widget.action, onPressed: _save),
      _address,
    );
  }

  /// What stands under the field: help or a fault.
  (String?, String?) _state(AppWords w, List<String> offers) {
    if (_taken.contains(_address)) return (null, w.abhaAddressTaken);
    if (!_fits) return (null, _tried || _typed.text.isNotEmpty ? w.abhaAddressShort : null);
    if (offers.contains(_address)) return (w.abhaAddressFree, null);
    if (_asked != _address) return (w.abhaAddressLooking, null);
    return switch (ref.watch(_options(_asked))) {
      AsyncData(value: AbhaAddressOptions(wantedIsFree: true)) => (w.abhaAddressFree, null),
      AsyncData(value: AbhaAddressOptions(wantedIsFree: false)) => (null, w.abhaAddressTaken),
      AsyncError() => (w.abhaAddressUnknown, null),
      _ => (w.abhaAddressLooking, null),
    };
  }
}

/// An address has small letters only.
class _Small extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(TextEditingValue old, TextEditingValue now) =>
      now.copyWith(text: now.text.toLowerCase());
}
