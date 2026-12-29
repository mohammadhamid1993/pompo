import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'api_client.dart';

/// A form that sends one request at a time and shows what the API answered.
/// The rules for each input live in the API only, so they cannot drift apart.
mixin Submitting<T extends ConsumerStatefulWidget> on ConsumerState<T> {
  bool _busy = false;
  ApiException? _failure;

  bool get busy => _busy;

  /// Whether [request] succeeded and the page is still there.
  Future<bool> submit(Future<void> Function() request) async {
    if (_busy) return false;
    setState(() {
      _busy = true;
      _failure = null;
    });
    ApiException? failure;
    try {
      await request();
    } on ApiException catch (error) {
      failure = error;
    } finally {
      if (mounted) {
        setState(() {
          _busy = false;
          _failure = failure;
        });
      }
    }
    return mounted && failure == null;
  }

  /// The text for the input called [field], or for the whole form when null.
  String? problem(
    String? field,
    String Function(String code, {String? field}) describe,
  ) => switch (_failure) {
    final failure? when failure.field == field => describe(
      failure.code,
      field: failure.field,
    ),
    _ => null,
  };

  /// Whatever went wrong, for a page without an input for each field.
  String? anyProblem(String Function(String code, {String? field}) describe) =>
      switch (_failure) {
        final failure? => describe(failure.code, field: failure.field),
        _ => null,
      };
}
