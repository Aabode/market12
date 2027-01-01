import 'dart:async';

import 'package:classified_marketplace_demo/data/repositories/marketplace_repository.dart';
import 'package:classified_marketplace_demo/localization/app_localization.dart';
import 'package:classified_marketplace_demo/services/realtime_service.dart';
import 'package:classified_marketplace_demo/services/supabase_service.dart';
import 'package:classified_marketplace_demo/theme/app_theme.dart';
import 'package:classified_marketplace_demo/views/widgets/app_state_view.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ConversationListScreen extends StatefulWidget {
  const ConversationListScreen({super.key});

  @override
  State<ConversationListScreen> createState() => _ConversationListScreenState();
}

class _ConversationListScreenState extends State<ConversationListScreen> {
  late Future<List<Map<String, dynamic>>> _conversations;

  @override
  void initState() {
    super.initState();
    _conversations = _load();
  }

  Future<List<Map<String, dynamic>>> _load() =>
      Get.find<MarketplaceRepository>().fetchConversations();

  String _tr(BuildContext context, String value) =>
      AppLocalization.translate(value, context);

  @override
  Widget build(BuildContext context) {
    String tr(String value) => _tr(context, value);
    return Scaffold(
      appBar: AppBar(title: Text(tr('Messages'))),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: _conversations,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const AppStateView(state: AppViewState.loading);
          }
          if (snapshot.hasError) {
            return AppStateView(
              state: AppViewState.error,
              message: snapshot.error.toString(),
              onRetry: () => setState(() => _conversations = _load()),
            );
          }
          final conversations =
              snapshot.data ?? const <Map<String, dynamic>>[];
          if (conversations.isEmpty) {
            return AppStateView(
              state: AppViewState.empty,
              title: tr('No conversations'),
              message: tr('Contact a seller to start a conversation.'),
            );
          }
          return RefreshIndicator(
            onRefresh: () async => setState(() => _conversations = _load()),
            child: ListView.separated(
              itemCount: conversations.length,
              separatorBuilder: (_, __) => const Divider(height: 1),
              itemBuilder: (context, index) {
                final row = conversations[index];
                final ad = row['advertisements'];
                final title = ad is Map
                    ? ad['title']?.toString() ?? tr('Advertisement')
                    : tr('Advertisement');
                return ListTile(
                  leading: const CircleAvatar(child: Icon(Icons.chat_bubble_outline)),
                  title: Text(title),
                  subtitle: Text(
                    row['last_message_at']?.toString() ??
                        row['updated_at']?.toString() ??
                        '',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => ConversationThreadScreen(
                        conversationId: row['id'].toString(),
                        title: title,
                      ),
                    ),
                  ).then((_) {
                    if (mounted) setState(() => _conversations = _load());
                  }),
                );
              },
            ),
          );
        },
      ),
    );
  }
}

class ConversationThreadScreen extends StatefulWidget {
  const ConversationThreadScreen({
    required this.conversationId,
    required this.title,
    super.key,
  });

  final String conversationId;
  final String title;

  @override
  State<ConversationThreadScreen> createState() =>
      _ConversationThreadScreenState();
}

class _ConversationThreadScreenState extends State<ConversationThreadScreen> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  List<Map<String, dynamic>> _messages = <Map<String, dynamic>>[];
  RealtimeSubscription? _subscription;
  bool _loading = true;
  bool _sending = false;
  String? _error;

  MarketplaceRepository get _repository => Get.find<MarketplaceRepository>();

  String _tr(BuildContext context, String value) =>
      AppLocalization.translate(value, context);

  @override
  void initState() {
    super.initState();
    unawaited(_loadMessages());
    try {
      _subscription = Get.find<RealtimeService>().subscribeToConversation(
        conversationId: widget.conversationId,
        onMessage: (_) => unawaited(_loadMessages()),
        onError: (error) {
          if (mounted) setState(() => _error = error.toString());
        },
      );
    } catch (error) {
      _error = error.toString();
    }
  }

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    final subscription = _subscription;
    if (subscription != null) unawaited(subscription.dispose());
    super.dispose();
  }

  Future<void> _loadMessages() async {
    try {
      final rows = await _repository.fetchMessages(widget.conversationId);
      await _repository.markConversationRead(widget.conversationId);
      if (!mounted) return;
      setState(() {
        _messages = rows;
        _loading = false;
        _error = null;
      });
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (_scrollController.hasClients) {
          _scrollController.jumpTo(_scrollController.position.maxScrollExtent);
        }
      });
    } catch (error) {
      if (mounted) {
        setState(() {
          _loading = false;
          _error = error.toString();
        });
      }
    }
  }

  Future<void> _send() async {
    final body = _messageController.text.trim();
    if (body.isEmpty || _sending) return;
    setState(() => _sending = true);
    try {
      await _repository.sendMessage(widget.conversationId, body);
      _messageController.clear();
      await _loadMessages();
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(error.toString())),
        );
      }
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    String tr(String value) => _tr(context, value);
    final userId = SupabaseService.client?.auth.currentUser?.id;
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: Text(widget.title)),
      body: Column(
        children: [
          if (_error != null)
            MaterialBanner(
              content: Text(_error!),
              actions: [
                TextButton(
                  onPressed: _loadMessages,
                  child: Text(tr('Retry')),
                ),
              ],
            ),
          Expanded(
            child: _loading
                ? const AppStateView(state: AppViewState.loading)
                : ListView.builder(
                    controller: _scrollController,
                    padding: const EdgeInsets.all(AppSpacing.md),
                    itemCount: _messages.length,
                    itemBuilder: (context, index) {
                      final message = _messages[index];
                      final own = message['sender_id']?.toString() == userId;
                      return Align(
                        alignment:
                            own ? AlignmentDirectional.centerEnd : AlignmentDirectional.centerStart,
                        child: Container(
                          constraints: const BoxConstraints(maxWidth: 300),
                          margin: const EdgeInsets.symmetric(vertical: 4),
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: own
                                ? scheme.primaryContainer
                                : scheme.surfaceContainerHighest,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Text(message['body']?.toString() ?? ''),
                        ),
                      );
                    },
                  ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _messageController,
                      maxLines: 4,
                      minLines: 1,
                      enabled: !_sending,
                      decoration: InputDecoration(
                        hintText: tr('Write a message'),
                        border: const OutlineInputBorder(),
                      ),
                      onSubmitted: (_) => _send(),
                    ),
                  ),
                  IconButton(
                    onPressed: _sending ? null : _send,
                    icon: _sending
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.send),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
