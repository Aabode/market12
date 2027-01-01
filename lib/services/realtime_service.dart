import 'package:classified_marketplace_demo/services/supabase_service.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class RealtimeChange {
  const RealtimeChange({required this.event, required this.record});

  final String event;
  final Map<String, dynamic> record;
}

/// A screen-owned Realtime channel. Call dispose from the screen's dispose
/// method; repeated calls are safe.
class RealtimeSubscription {
  RealtimeSubscription(this._client, this._channel);

  final SupabaseClient _client;
  final RealtimeChannel _channel;
  bool _disposed = false;

  bool get isDisposed => _disposed;

  Future<void> dispose() async {
    if (_disposed) return;
    _disposed = true;
    await _client.removeChannel(_channel);
  }
}

/// Screen-scoped Postgres-change subscriptions.
///
/// These use public channel envelopes deliberately: Postgres Changes applies
/// the SELECT grants and table RLS policies using the user's JWT. Realtime
/// Authorization on realtime.messages governs Broadcast/Presence, not table
/// changes, and a private-channel join itself requires a Broadcast/Presence
/// read permission. The app therefore registers no Broadcast/Presence or track
/// handlers. A Flutter filter is not a security boundary. Only INSERT/UPDATE
/// events are subscribed because Postgres Changes cannot authorize DELETE
/// payloads; the database also uses default replica identity so DELETE old_records
/// contain primary keys rather than complete private rows. Each returned handle
/// belongs to one screen and must be disposed when that screen is disposed.
class RealtimeService {
  RealtimeService({SupabaseClient? client}) : _providedClient = client;

  final SupabaseClient? _providedClient;
  int _channelSequence = 0;

  SupabaseClient get _client => _providedClient ?? SupabaseService.requireClient;

  RealtimeSubscription subscribeToConversation({
    required String conversationId,
    required void Function(RealtimeChange change) onMessage,
    void Function(RealtimeChange change)? onConversation,
    void Function(Object error)? onError,
  }) {
    _requireUser();
    _validateUuid(conversationId, 'conversation');
    final channel = _newChannel('conversation', conversationId);
    // Postgres Changes does not apply RLS to DELETE events. Subscribe only to
    // inserts/updates here; screens refetch after a delete instead of receiving
    // an unauthorized deleted-row payload.
    for (final event in <PostgresChangeEvent>[
      PostgresChangeEvent.insert,
      PostgresChangeEvent.update,
    ]) {
      channel.onPostgresChanges(
        event: event,
        schema: 'public',
        table: 'messages',
        filter: _equals('conversation_id', conversationId.toLowerCase()),
        callback: (payload) => _emit(onMessage, payload),
      );
    }
    final conversationCallback = onConversation;
    if (conversationCallback != null) {
      for (final event in <PostgresChangeEvent>[
        PostgresChangeEvent.insert,
        PostgresChangeEvent.update,
      ]) {
        channel.onPostgresChanges(
          event: event,
          schema: 'public',
          table: 'conversations',
          filter: _equals('id', conversationId.toLowerCase()),
          callback: (payload) => _emit(conversationCallback, payload),
        );
      }
    }
    _subscribe(channel, onError);
    return RealtimeSubscription(_client, channel);
  }

  RealtimeSubscription subscribeToNotifications({
    required String userId,
    required void Function(RealtimeChange change) onNotification,
    void Function(Object error)? onError,
  }) {
    final user = _requireUser();
    if (user.id.toLowerCase() != userId.toLowerCase()) {
      throw StateError('A user can subscribe only to their own notifications.');
    }
    final channel = _newChannel('notifications', userId);
    for (final event in <PostgresChangeEvent>[
      PostgresChangeEvent.insert,
      PostgresChangeEvent.update,
    ]) {
      channel.onPostgresChanges(
        event: event,
        schema: 'public',
        table: 'notifications',
        filter: _equals('user_id', userId.toLowerCase()),
        callback: (payload) => _emit(onNotification, payload),
      );
    }
    _subscribe(channel, onError);
    return RealtimeSubscription(_client, channel);
  }

  RealtimeChannel _newChannel(String scope, String id) {
    _channelSequence += 1;
    return _client.channel(
      '$scope:${id.toLowerCase()}:${_channelSequence}',
      opts: const RealtimeChannelConfig(
        private: false,
        enabled: false,
      ),
    );
  }

  void _subscribe(
    RealtimeChannel channel,
    void Function(Object error)? onError,
  ) {
    channel.subscribe((status, error) {
      if (status == RealtimeSubscribeStatus.channelError ||
          status == RealtimeSubscribeStatus.timedOut) {
        onError?.call(
          error ?? StateError('Realtime subscription failed: $status'),
        );
      }
    });
  }

  static void _emit(
    void Function(RealtimeChange change) callback,
    PostgresChangePayload payload,
  ) {
    callback(
      RealtimeChange(
        event: payload.eventType.name.toUpperCase(),
        record: Map<String, dynamic>.from(payload.newRecord),
      ),
    );
  }

  static PostgresChangeFilter _equals(String column, String value) =>
      PostgresChangeFilter(
        type: PostgresChangeFilterType.eq,
        column: column,
        value: value,
      );

  User _requireUser() {
    final user = _client.auth.currentUser;
    if (user == null) throw StateError('Authentication required.');
    return user;
  }

  static void _validateUuid(String value, String label) {
    final valid = RegExp(
      r'^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$',
    ).hasMatch(value);
    if (!valid) throw ArgumentError.value(value, label, 'Invalid UUID');
  }
}
