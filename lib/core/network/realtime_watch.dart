import 'dart:async';

import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:vegham_delivery/core/errors/error_mapper.dart';
import 'package:vegham_delivery/core/utils/app_logger.dart';

int _channelSeq = 0;

/// Live query: emits [fetch]'s result now, then again whenever a row in any of
/// [tables] changes (ADR-0006).
///
/// Realtime events are used only as a "something changed" signal. Every change
/// re-runs the original query (debounced), so counts, filters and pagination
/// are always correct and computed by the server. RLS still applies to both the
/// events and the query. The channel is removed when the stream is cancelled
/// (e.g. when the Riverpod provider is disposed).
Stream<T> realtimeWatch<T>({
  required SupabaseClient client,
  required List<String> tables,
  required Future<T> Function() fetch,
  Duration debounce = const Duration(milliseconds: 300),
}) {
  late final StreamController<T> controller;
  RealtimeChannel? channel;
  Timer? timer;
  var subscribedOnce = false;

  Future<void> load() async {
    try {
      final value = await guard(fetch);
      if (!controller.isClosed) controller.add(value);
    } on Object catch (error, stackTrace) {
      if (!controller.isClosed) controller.addError(error, stackTrace);
    }
  }

  void scheduleLoad() {
    timer?.cancel();
    timer = Timer(debounce, load);
  }

  controller = StreamController<T>(
    onListen: () {
      unawaited(load());
      var ch = client.channel('watch-${tables.join('-')}-${_channelSeq++}');
      for (final table in tables) {
        ch = ch.onPostgresChanges(
          event: PostgresChangeEvent.all,
          schema: 'public',
          table: table,
          callback: (_) => scheduleLoad(),
        );
      }
      channel = ch.subscribe((status, error) {
        if (status == RealtimeSubscribeStatus.subscribed) {
          // After a reconnect we may have missed events: refetch once.
          if (subscribedOnce) scheduleLoad();
          subscribedOnce = true;
        } else if (error != null) {
          AppLogger.warn('Realtime channel issue on $tables: $status', error);
        }
      });
    },
    onCancel: () async {
      timer?.cancel();
      final ch = channel;
      channel = null;
      if (ch != null) await client.removeChannel(ch);
    },
  );

  return controller.stream;
}
