// lib/features/conversation/presentation/bloc/conversation_bloc.dart
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/usecase/usecase.dart';
import '../../data/datasources/conversation_remote_datasource.dart';
import '../../domain/usecases/create_conversation_usecase.dart';
import '../../domain/usecases/delete_conversation_usecase.dart';
import '../../domain/usecases/get_conversation_usecase.dart';
import '../../domain/usecases/get_all_conversation_usecase.dart';
import '../../domain/usecases/update_conversation_usecase.dart';
import 'conversation_event.dart';
import 'conversation_state.dart';

class ConversationBloc extends Bloc<ConversationEvent, ConversationState> {
  final GetAllConversationUseCase getAllUseCase;
  final GetConversationUseCase getUseCase;
  final CreateConversationUseCase createUseCase;
  final UpdateConversationUseCase updateUseCase;
  final DeleteConversationUseCase deleteUseCase;

  final ConversationRemoteDataSource _ds;

  /// The officer's actor_id — MUST match participant.id in conversation data.
  /// Injected from auth state at DI time (user.actor_id, not user.id).
  final String currentUserId;
  final String currentUserName;
  final String currentUserRole;

  ConversationBloc({
    required this.getAllUseCase,
    required this.getUseCase,
    required this.createUseCase,
    required this.updateUseCase,
    required this.deleteUseCase,
    required ConversationRemoteDataSource dataSource,
    required this.currentUserId,
    required this.currentUserName,
    required this.currentUserRole,
  })  : _ds = dataSource,
        super(ConversationInitial()) {
    // Seed the name cache with the current officer at construction so
    // their own messages never fall through to ULID display.
    _ds.registerName(currentUserId, currentUserName);

    debugPrint('╔══════════════════════════════════════════════╗');
    debugPrint('║  ConversationBloc — Officer Identity         ║');
    debugPrint('║  currentUserId  : $currentUserId');
    debugPrint('║  currentUserName: $currentUserName');
    debugPrint('║  currentUserRole: $currentUserRole');
    debugPrint('╚══════════════════════════════════════════════╝');

    on<ConversationLoadAllRequested>(_onLoadAll);
    on<ConversationLoadOneRequested>(_onLoadOne);
    on<ConversationCreateRequested>(_onCreate);
    on<ConversationUpdateRequested>(_onUpdate);
    on<ConversationDeleteRequested>(_onDelete);
    on<ConversationFormReset>((_, emit) => emit(ConversationInitial()));
    on<ConversationLoadMessagesRequested>(_onLoadMessages);
    on<ConversationSendMessageRequested>(_onSendMessage);
    on<ConversationAutoReplyReceived>(_onAutoReply);
    on<ConversationTypingStarted>(_onTypingStarted);
    on<ConversationTypingStopped>(_onTypingStopped);
    on<ConversationDeleteMessageRequested>(_onDeleteMessage);
    on<ConversationTogglePinRequested>(_onTogglePin);
    on<ConversationToggleStarRequested>(_onToggleStar);
    on<ConversationAddReactionRequested>(_onAddReaction);
    on<ConversationEditMessageRequested>(_onEditMessage);
    on<ConversationViewReadReceipts>(_onViewReadReceipts);
    on<ConversationSearchMessages>(_onSearchMessages);
    on<ConversationClearSearch>(_onClearSearch);
    on<ConversationForwardMessageRequested>(_onForwardMessage);
    on<ConversationBroadcastRequested>(_onBroadcast);
    on<ConversationCloseRequested>(_onClose);
    on<ConversationReopenRequested>(_onReopen);
    on<ConversationAddParticipantRequested>(_onAddParticipant);
    on<ConversationRemoveParticipantRequested>(_onRemoveParticipant);
    on<ConversationPrivateReplyRequested>(_onPrivateReply);
    on<ConversationStartNewRequested>(_onStartNew);

    _ds.onAutoReply = (convId, _) {
      if (!isClosed) add(ConversationAutoReplyReceived(convId));
    };
    _ds.onTypingStart = (convId, name) {
      if (!isClosed) add(ConversationTypingStarted(convId, name));
    };
    _ds.onTypingStop = (convId) {
      if (!isClosed) add(ConversationTypingStopped(convId));
    };
  }

  // ── Public name-cache accessor ────────────────────────────
  // Called by ConversationFormPage._rebuildContacts() to pre-seed every
  // officer / customer name before any conversation is opened.
  void registerName(String actorId, String name) =>
      _ds.registerName(actorId, name);

  // ── Reload helper ─────────────────────────────────────────

  Future<void> _reloadChat(
    String convId,
    Emitter<ConversationState> emit,
  ) async {
    final conv = await _ds.getById(convId);
    final msgs = await _ds.getMessages(convId);
    final pinned = _ds.getPinnedMessages(convId);

    debugPrint('┌─ _reloadChat ──────────────────────────────');
    debugPrint('│ type: ${conv.type.name}  p: ${conv.participants.length}');
    for (final p in conv.participants) {
      final match = p.id.toLowerCase() == currentUserId.toLowerCase();
      debugPrint('│  ${match ? "✓" : "✗"} id=${p.id} name=${p.name}');
    }
    debugPrint('│ hasParticipant=${conv.hasParticipant(currentUserId)}');
    debugPrint('└────────────────────────────────────────────');

    final currentTyping = state is ConversationChatLoaded
        ? (state as ConversationChatLoaded).typingUser
        : null;
    final currentSearch = state is ConversationChatLoaded
        ? (state as ConversationChatLoaded).searchResults
        : null;
    final currentQuery = state is ConversationChatLoaded
        ? (state as ConversationChatLoaded).searchQuery
        : null;
    emit(ConversationChatLoaded(
      conversation: conv,
      messages: msgs,
      typingUser: currentTyping,
      pinnedMessages: pinned,
      searchResults: currentSearch,
      searchQuery: currentQuery,
    ));
  }

  // ── LIST ─────────────────────────────────────────────────

  Future<void> _onLoadAll(
    ConversationLoadAllRequested e,
    Emitter<ConversationState> emit,
  ) async {
    emit(ConversationLoading());
    final result = await getAllUseCase(NoParams());
    result.fold((f) => emit(ConversationFailure(f.message)), (items) {
      final mine = items.where((c) => c.hasParticipant(currentUserId)).length;
      debugPrint('ConversationLoadAll: total=${items.length} mine=$mine');
      return items.isEmpty
          ? emit(ConversationEmpty())
          : emit(ConversationListLoaded(items));
    });
  }

  Future<void> _onLoadOne(
    ConversationLoadOneRequested e,
    Emitter<ConversationState> emit,
  ) async {
    emit(ConversationLoading());
    try {
      await _reloadChat(e.id, emit);
      await _ds.markAsRead(e.id);
    } catch (ex) {
      emit(ConversationFailure(ex.toString()));
    }
  }

  Future<void> _onCreate(
    ConversationCreateRequested e,
    Emitter<ConversationState> emit,
  ) async {
    emit(ConversationLoading());
    final result = await createUseCase(e.params);
    result.fold(
      (f) => emit(ConversationFailure(f.message)),
      (_) => emit(ConversationOperationSuccess('Conversation created')),
    );
  }

  Future<void> _onUpdate(
    ConversationUpdateRequested e,
    Emitter<ConversationState> emit,
  ) async {
    emit(ConversationLoading());
    final result =
        await updateUseCase(UpdateConversationParams(entity: e.entity));
    result.fold(
      (f) => emit(ConversationFailure(f.message)),
      (_) => emit(ConversationOperationSuccess('Conversation updated')),
    );
  }

  Future<void> _onDelete(
    ConversationDeleteRequested e,
    Emitter<ConversationState> emit,
  ) async {
    emit(ConversationLoading());
    final result = await deleteUseCase(DeleteConversationParams(id: e.id));
    result.fold(
      (f) => emit(ConversationFailure(f.message)),
      (_) => emit(ConversationOperationSuccess('Conversation deleted')),
    );
  }

  // ── CHAT ─────────────────────────────────────────────────

  Future<void> _onLoadMessages(
    ConversationLoadMessagesRequested e,
    Emitter<ConversationState> emit,
  ) async {
    emit(ConversationLoading());
    try {
      await _reloadChat(e.conversationId, emit);
    } catch (ex) {
      emit(ConversationFailure(ex.toString()));
    }
  }

  Future<void> _onSendMessage(
    ConversationSendMessageRequested e,
    Emitter<ConversationState> emit,
  ) async {
    try {
      await _ds.sendMessage(
        convId: e.conversationId,
        content: e.content,
        imageUrl: e.imageUrl,
        replyToId: e.replyToId,
        replyToSenderName: e.replyToSenderName,
        replyToContent: e.replyToContent,
        mentionedUserIds: e.mentionedUserIds,
        forwardedFromConvId: e.forwardedFromConvId,
        forwardedFromSenderName: e.forwardedFromSenderName,
        voiceDurationSeconds: e.voiceDurationSeconds,
      );
      await _reloadChat(e.conversationId, emit);
    } catch (ex) {
      emit(ConversationFailure(ex.toString()));
    }
  }

  Future<void> _onAutoReply(
    ConversationAutoReplyReceived e,
    Emitter<ConversationState> emit,
  ) async {
    if (state is! ConversationChatLoaded) return;
    if ((state as ConversationChatLoaded).conversation.id != e.conversationId)
      return;
    try {
      await _reloadChat(e.conversationId, emit);
    } catch (_) {}
  }

  void _onTypingStarted(
    ConversationTypingStarted e,
    Emitter<ConversationState> emit,
  ) {
    if (state is! ConversationChatLoaded) return;
    final s = state as ConversationChatLoaded;
    if (s.conversation.id != e.conversationId) return;
    emit(s.copyWith(typingUser: e.senderName));
  }

  void _onTypingStopped(
    ConversationTypingStopped e,
    Emitter<ConversationState> emit,
  ) {
    if (state is! ConversationChatLoaded) return;
    final s = state as ConversationChatLoaded;
    if (s.conversation.id != e.conversationId) return;
    emit(s.copyWith(clearTyping: true));
  }

  // ── MESSAGE OPS ───────────────────────────────────────────

  Future<void> _onDeleteMessage(
    ConversationDeleteMessageRequested e,
    Emitter<ConversationState> emit,
  ) async {
    try {
      await _ds.deleteMessage(e.conversationId, e.messageId);
      await _reloadChat(e.conversationId, emit);
    } catch (ex) {
      emit(ConversationFailure(ex.toString()));
    }
  }

  Future<void> _onTogglePin(
    ConversationTogglePinRequested e,
    Emitter<ConversationState> emit,
  ) async {
    try {
      await _ds.togglePin(e.conversationId, e.messageId);
      await _reloadChat(e.conversationId, emit);
    } catch (ex) {
      emit(ConversationFailure(ex.toString()));
    }
  }

  Future<void> _onToggleStar(
    ConversationToggleStarRequested e,
    Emitter<ConversationState> emit,
  ) async {
    try {
      await _ds.toggleStar(e.conversationId, e.messageId);
      await _reloadChat(e.conversationId, emit);
    } catch (ex) {
      emit(ConversationFailure(ex.toString()));
    }
  }

  Future<void> _onAddReaction(
    ConversationAddReactionRequested e,
    Emitter<ConversationState> emit,
  ) async {
    try {
      await _ds.addReaction(e.conversationId, e.messageId, e.emoji);
      await _reloadChat(e.conversationId, emit);
    } catch (ex) {
      emit(ConversationFailure(ex.toString()));
    }
  }

  Future<void> _onEditMessage(
    ConversationEditMessageRequested e,
    Emitter<ConversationState> emit,
  ) async {
    try {
      await _ds.editMessage(e.conversationId, e.messageId, e.newContent);
      await _reloadChat(e.conversationId, emit);
    } catch (ex) {
      emit(ConversationFailure(ex.toString()));
    }
  }

  Future<void> _onViewReadReceipts(
    ConversationViewReadReceipts e,
    Emitter<ConversationState> emit,
  ) async {
    try {
      final receipts = await _ds.getReadReceipts(e.conversationId, e.messageId);
      emit(ConversationReadReceiptsLoaded(
          receipts: receipts, messageId: e.messageId));
    } catch (ex) {
      emit(ConversationFailure(ex.toString()));
    }
  }

  void _onSearchMessages(
    ConversationSearchMessages e,
    Emitter<ConversationState> emit,
  ) {
    if (state is! ConversationChatLoaded) return;
    final s = state as ConversationChatLoaded;
    if (e.query.isEmpty) {
      emit(s.copyWith(clearSearch: true));
      return;
    }
    final results = _ds.searchMessages(e.conversationId, e.query);
    final effective = results.isNotEmpty
        ? results
        : s.messages
            .where(
                (m) => m.content.toLowerCase().contains(e.query.toLowerCase()))
            .toList();
    emit(s.copyWith(searchResults: effective, searchQuery: e.query));
  }

  void _onClearSearch(
    ConversationClearSearch e,
    Emitter<ConversationState> emit,
  ) {
    if (state is! ConversationChatLoaded) return;
    emit((state as ConversationChatLoaded).copyWith(clearSearch: true));
  }

  // ── FORWARD ──────────────────────────────────────────────

  Future<void> _onForwardMessage(
    ConversationForwardMessageRequested e,
    Emitter<ConversationState> emit,
  ) async {
    try {
      await _ds.sendMessage(
        convId: e.targetConversationId,
        content: e.content,
        forwardedFromConvId: e.originalConvId,
        forwardedFromSenderName: e.originalSenderName,
      );
      if (state is ConversationChatLoaded) {
        final s = state as ConversationChatLoaded;
        if (s.conversation.id == e.targetConversationId) {
          await _reloadChat(e.targetConversationId, emit);
        }
      }
    } catch (ex) {
      emit(ConversationFailure(ex.toString()));
    }
  }

  // ── BROADCAST ─────────────────────────────────────────────

  Future<void> _onBroadcast(
    ConversationBroadcastRequested e,
    Emitter<ConversationState> emit,
  ) async {
    try {
      final sent = await _ds.broadcastMessage(e.conversationIds, e.content);
      emit(ConversationBroadcastSuccess(sent));
    } catch (ex) {
      emit(ConversationFailure(ex.toString()));
    }
  }

  // ── GROUP MANAGEMENT ──────────────────────────────────────

  Future<void> _onClose(
    ConversationCloseRequested e,
    Emitter<ConversationState> emit,
  ) async {
    try {
      await _ds.closeConversation(e.conversationId);
      await _reloadChat(e.conversationId, emit);
    } catch (ex) {
      emit(ConversationFailure(ex.toString()));
    }
  }

  Future<void> _onReopen(
    ConversationReopenRequested e,
    Emitter<ConversationState> emit,
  ) async {
    try {
      await _ds.reopenConversation(e.conversationId);
      await _reloadChat(e.conversationId, emit);
    } catch (ex) {
      emit(ConversationFailure(ex.toString()));
    }
  }

  Future<void> _onAddParticipant(
    ConversationAddParticipantRequested e,
    Emitter<ConversationState> emit,
  ) async {
    try {
      await _ds.addParticipant(
          e.conversationId, e.participantId, e.name, e.role);
      await _reloadChat(e.conversationId, emit);
    } catch (ex) {
      emit(ConversationFailure(ex.toString()));
    }
  }

  Future<void> _onRemoveParticipant(
    ConversationRemoveParticipantRequested e,
    Emitter<ConversationState> emit,
  ) async {
    try {
      await _ds.removeParticipant(e.conversationId, e.participantId, e.name);
      await _reloadChat(e.conversationId, emit);
    } catch (ex) {
      emit(ConversationFailure(ex.toString()));
    }
  }

  // ── PRIVATE REPLY ─────────────────────────────────────────

  Future<void> _onPrivateReply(
    ConversationPrivateReplyRequested e,
    Emitter<ConversationState> emit,
  ) async {
    try {
      final convId = await _ds.createPrivateFromGroup(
        e.participantId,
        e.participantName,
        e.participantRole,
        e.message,
      );
      emit(ConversationNewCreated(convId));
    } catch (ex) {
      emit(ConversationFailure(ex.toString()));
    }
  }

  // ── NEW CONVERSATION ──────────────────────────────────────

  Future<void> _onStartNew(
    ConversationStartNewRequested e,
    Emitter<ConversationState> emit,
  ) async {
    emit(ConversationLoading());
    try {
      // Pre-seed names so detail page resolves immediately.
      for (final p in e.participants) {
        final id = p['id'] ?? '';
        final name = p['name'] ?? '';
        if (id.isNotEmpty && name.isNotEmpty) _ds.registerName(id, name);
      }

      // Always include SELF so hasParticipant() is true on detail page.
      final participantMaps = <Map<String, dynamic>>[
        {
          'id': currentUserId,
          'name': currentUserName,
          'role': currentUserRole,
          'joined_at': DateTime.now().toIso8601String(),
          'online_status': 'online',
          'last_seen_at': null,
        },
        ...e.participants.map((p) => {
              'id': p['id']!,
              'name': p['name']!,
              'role': p['role']!,
              'joined_at': DateTime.now().toIso8601String(),
              'online_status': 'offline',
              'last_seen_at': null,
            }),
      ];

      final body = e.type == 'group'
          ? {
              'type': e.type,
              'title': e.title,
              '_currentUserId': currentUserId,
              'participants': participantMaps,
            }
          : {
              'type': e.type,
              'recipient_actor_id': e.participants.first['id'],
              'participants': participantMaps,
            };

      final conv = await _ds.create(body);

      if (e.firstMessage != null && e.firstMessage!.isNotEmpty) {
        await Future.delayed(const Duration(milliseconds: 300));
        await _ds.sendMessage(convId: conv.id, content: e.firstMessage!);
      }

      emit(ConversationNewCreated(conv.id));
    } catch (ex) {
      emit(ConversationFailure(ex.toString()));
    }
  }
}
