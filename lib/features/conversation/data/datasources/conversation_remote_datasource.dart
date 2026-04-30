// lib/features/conversation/data/datasources/conversation_remote_datasource.dart
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import '../../../../core/error/exceptions.dart';
import '../models/conversation_model.dart';
import '../models/message_model.dart';
import '../../domain/entities/message_entity.dart';

// ── Contact model returned by fetchOrgMembers ────────────────
class OrgMemberContact {
  final String actorId;
  final String name;
  final String role;

  const OrgMemberContact({
    required this.actorId,
    required this.name,
    required this.role,
  });

  Map<String, String> toContactMap() => {
        'id': actorId,
        'name': name,
        'role': role,
      };
}

abstract class ConversationRemoteDataSource {
  Future<List<ConversationModel>> getAll();
  Future<ConversationModel> getById(String id);
  Future<ConversationModel> create(Map<String, dynamic> data);
  Future<ConversationModel> update(String id, Map<String, dynamic> data);
  Future<void> delete(String id);

  Future<List<MessageModel>> getMessages(String convId, {int perPage = 50});
  Future<MessageModel> sendMessage({
    required String convId,
    required String content,
    String? imageUrl,
    String? replyToId,
    String? replyToSenderName,
    String? replyToContent,
    List<String>? mentionedUserIds,
    String? forwardedFromConvId,
    String? forwardedFromSenderName,
    int? voiceDurationSeconds,
  });
  Future<void> deleteMessage(String convId, String msgId);
  Future<void> markAsRead(String convId);

  Future<void> addReaction(String convId, String msgId, String emoji);

  Future<void> togglePin(String convId, String msgId);
  List<MessageModel> getPinnedMessages(String convId);

  Future<void> toggleStar(String convId, String msgId);
  List<MessageModel> getStarredMessages();

  Future<void> editMessage(String convId, String msgId, String newContent);

  Future<List<ReadReceipt>> getReadReceipts(String convId, String msgId);

  List<MessageModel> searchMessages(String convId, String query);

  Future<void> closeConversation(String convId);
  Future<void> reopenConversation(String convId);

  Future<void> addParticipant(
    String convId,
    String pId,
    String name,
    String role,
  );
  Future<void> removeParticipant(String convId, String pId, String name);

  Future<int> broadcastMessage(List<String> convIds, String content);

  Future<String> createPrivateFromGroup(
    String participantId,
    String participantName,
    String participantRole,
    String? message,
  );

  /// Fetch all active org members from the platform API.
  /// Hits GET /api/v1/orgs/{orgId}/members and seeds the name cache.
  /// [currentUserId] is excluded from results.
  Future<List<OrgMemberContact>> fetchOrgMembers(
    String orgId,
    String currentUserId,
  );

  void Function(String conversationId, MessageModel message)? onAutoReply;
  void Function(String conversationId, String senderName)? onTypingStart;
  void Function(String conversationId)? onTypingStop;

  /// Actor-ID → display name cache.
  Map<String, String> get nameCache;

  /// Register a known actor name (called at DI time with current user).
  void registerName(String actorId, String name);
}

class ConversationRemoteDataSourceImpl implements ConversationRemoteDataSource {
  final Dio _dio;
  ConversationRemoteDataSourceImpl({required Dio dio}) : _dio = dio;

  static const _base = 'communications';
  static const _platformBase = 'platform';

  @override
  void Function(String, MessageModel)? onAutoReply;
  @override
  void Function(String, String)? onTypingStart;
  @override
  void Function(String)? onTypingStop;

  /// Type cache: conversation ID → 'direct' | 'group'
  final Map<String, String> _typeCache = {};

  /// Actor-ID → display name cache.
  /// Populated from:
  ///   1. registerName() called at DI time with the current user
  ///   2. fetchOrgMembers() — all branch members including name + role
  ///   3. Participant data in getAll() / getById() responses
  ///   4. Message sender_name in getMessages() responses
  final Map<String, String> _nameCache = {};

  @override
  Map<String, String> get nameCache => Map.unmodifiable(_nameCache);

  @override
  void registerName(String actorId, String name) {
    if (actorId.isNotEmpty && name.isNotEmpty) {
      _nameCache[actorId] = name;
    }
  }

  // ── Helpers ───────────────────────────────────────────────

  /// Returns true if the value looks like a raw ULID.
  bool _isUlid(String? v) {
    if (v == null || v.length != 26) return false;
    return RegExp(r'^[0-9A-Z]{26}$', caseSensitive: false).hasMatch(v);
  }

  /// Resolve a name: use cache when the raw value is a ULID or absent.
  String _resolveName(String? raw, String? actorId) {
    // Non-ULID string from API → use it and cache it
    if (raw != null && raw.isNotEmpty && !_isUlid(raw)) {
      if (actorId != null && actorId.isNotEmpty) {
        _nameCache[actorId] = raw;
      }
      return raw;
    }
    // Try the cache by ID
    final id = actorId ?? raw ?? '';
    if (_nameCache.containsKey(id)) return _nameCache[id]!;
    // Case-insensitive fallback
    final lower = id.toLowerCase();
    for (final entry in _nameCache.entries) {
      if (entry.key.toLowerCase() == lower) return entry.value;
    }
    // Last resort: truncated ID
    if (id.length > 8) {
      return '${id.substring(0, 4)}…${id.substring(id.length - 4)}';
    }
    return id.isNotEmpty ? id : 'Unknown';
  }

  /// Cache name from a participant map. Handles actor_id / id / name /
  /// display_name / full_name field variants.
  void _cacheParticipantName(Map<String, dynamic> p) {
    final id = p['actor_id'] as String? ?? p['id'] as String? ?? '';
    final name = p['name'] as String? ??
        p['display_name'] as String? ??
        p['full_name'] as String? ??
        '';
    if (id.isNotEmpty && name.isNotEmpty && !_isUlid(name)) {
      _nameCache[id] = name;
    }
  }

  /// Unwraps a standard Laravel JSON resource response.
  Map<String, dynamic> _unwrapResponse(dynamic raw, {String? wrapperKey}) {
    if (raw is! Map<String, dynamic>) return <String, dynamic>{};
    if (wrapperKey != null && raw[wrapperKey] is Map) {
      return raw[wrapperKey] as Map<String, dynamic>;
    }
    if (raw.containsKey('data') && raw['data'] is Map<String, dynamic>) {
      final inner = raw['data'] as Map<String, dynamic>;
      if (wrapperKey != null && inner[wrapperKey] is Map) {
        return inner[wrapperKey] as Map<String, dynamic>;
      }
      return inner;
    }
    return raw;
  }

  String _scope(String convId) =>
      _typeCache[convId] == 'group' ? 'groups' : 'conversations';

  String _msgScope(String convId) =>
      _typeCache[convId] == 'group' ? 'group' : 'dm';

  // ── Normalizers ───────────────────────────────────────────

  Map<String, dynamic> _normalizeDirect(Map<String, dynamic> j) {
    debugPrint(
      '  [_normalizeDirect] id=${j['id']} '
      'initiator=${j['initiator_actor_id']} '
      'recipient=${j['recipient_actor_id']}',
    );

    // If the API already sent a participants array, use it
    final existing = j['participants'] as List?;
    if (existing != null && existing.isNotEmpty) {
      for (final p in existing) {
        if (p is Map<String, dynamic>) _cacheParticipantName(p);
      }
      return j;
    }

    final initiatorId = j['initiator_actor_id'] as String? ??
        j['initiator_id'] as String? ??
        '';
    final recipientId = j['recipient_actor_id'] as String? ??
        j['recipient_id'] as String? ??
        '';
    final now = DateTime.now().toIso8601String();

    final initiatorName = _resolveName(
      j['initiator_name'] as String? ??
          j['initiator_display_name'] as String? ??
          j['initiator_full_name'] as String?,
      initiatorId,
    );
    final recipientName = _resolveName(
      j['recipient_name'] as String? ??
          j['recipient_display_name'] as String? ??
          j['recipient_full_name'] as String?,
      recipientId,
    );

    return {
      ...j,
      'type': 'direct',
      'status': j['status'] as String? ?? 'open',
      'unread_count': j['unread_count'] ?? 0,
      'created_at': j['created_at'] ?? now,
      'participants': [
        {
          'id': initiatorId,
          'name': initiatorName,
          'role': j['initiator_role'] as String? ?? 'unknown',
          'joined_at': now,
          'online_status': j['initiator_online_status'] as String? ?? 'offline',
          'last_seen_at': j['initiator_last_seen_at'],
        },
        {
          'id': recipientId,
          'name': recipientName,
          'role': j['recipient_role'] as String? ?? 'unknown',
          'joined_at': now,
          'online_status': j['recipient_online_status'] as String? ?? 'offline',
          'last_seen_at': j['recipient_last_seen_at'],
        },
      ],
    };
  }

  Map<String, dynamic> _normalizeGroup(Map<String, dynamic> j) {
    final rawP = j['participants'] as List<dynamic>? ?? [];
    final now = DateTime.now().toIso8601String();

    final participants = rawP.map((p) {
      final m = p as Map<String, dynamic>;
      final id = m['actor_id'] as String? ?? m['id'] as String? ?? '';
      _cacheParticipantName(m);
      final name = _resolveName(
        m['name'] as String? ??
            m['display_name'] as String? ??
            m['full_name'] as String?,
        id,
      );
      return {
        'id': id,
        'name': name,
        'role': m['role'] as String? ?? 'member',
        'joined_at': m['created_at'] as String? ?? now,
        'online_status': m['online_status'] as String? ?? 'offline',
        'last_seen_at': m['last_seen_at'],
      };
    }).toList();

    return {
      ...j,
      'type': 'group',
      'status': j['status'] as String? ?? 'open',
      'title': j['name'] as String? ?? j['title'] as String?,
      'participants': participants,
      'unread_count': j['unread_count'] ?? 0,
      'created_at': j['created_at'] ?? now,
    };
  }

  Future<void> _enrichPresence(List<Map<String, dynamic>> participants) async {
    final actorIds = participants
        .map((p) => p['id'] as String? ?? '')
        .where((id) => id.isNotEmpty)
        .toList();
    if (actorIds.isEmpty) return;
    try {
      final r = await _dio.post(
        '$_base/presence/bulk',
        data: {'actor_ids': actorIds},
      );
      final presenceList = r.data is List
          ? r.data as List
          : (r.data is Map ? (r.data['data'] as List? ?? []) : []);
      final presenceMap = <String, Map<String, dynamic>>{};
      for (final p in presenceList) {
        final m = p as Map<String, dynamic>;
        final aid = m['actor_id'] as String? ?? '';
        if (aid.isNotEmpty) presenceMap[aid] = m;
      }
      for (final participant in participants) {
        final pid = participant['id'] as String? ?? '';
        final presence = presenceMap[pid];
        if (presence != null) {
          participant['online_status'] =
              (presence['is_online'] == true) ? 'online' : 'offline';
          participant['last_seen_at'] = presence['last_seen_at'];
        }
      }
    } catch (_) {
      // Best-effort
    }
  }

  String _detectType(Map<String, dynamic> data) {
    final typeField = data['type'] as String?;
    if (typeField == 'group') return 'group';
    if (typeField == 'direct') return 'direct';
    if (data.containsKey('name') && data['name'] != null) return 'group';
    if (data.containsKey('participant_ids')) return 'group';
    if (data.containsKey('initiator_actor_id') ||
        data.containsKey('recipient_actor_id')) return 'direct';
    return 'direct';
  }

  // ── Org Members ───────────────────────────────────────────

  /// Fetch all active members of the given org (branch) from the platform
  /// members API. Seeds the name cache so every subsequent conversation /
  /// message can resolve actor IDs to human-readable names.
  ///
  /// Endpoint: GET /api/v1/orgs/{orgId}/members?status=active&per_page=200
  ///
  /// Response shape (Laravel paginated):
  /// {
  ///   "data": [
  ///     {
  ///       "id": "<membership_ulid>",
  ///       "user_id": "<user_ulid>",
  ///       "org_id": "<org_ulid>",
  ///       "org_role_id": "...",
  ///       "level": 50,
  ///       "status": "active",
  ///       "user": {
  ///         "id": "...",
  ///         "actor_id": "<actor_ulid>",   ← this is the key we need
  ///         "username": "john_doe",
  ///         "actor": { "display_name": "John Doe" }
  ///       },
  ///       "org_role": { "name": "officer", "slug": "officer" }
  ///     }
  ///   ]
  /// }
  @override
  Future<List<OrgMemberContact>> fetchOrgMembers(
    String orgId,
    String currentUserId,
  ) async {
    try {
      final r = await _dio.get(
        'orgs/$orgId/members',
        queryParameters: {'status': 'active', 'per_page': 200},
      );

      final raw = r.data;
      List<dynamic> list;
      if (raw is Map) {
        list = raw['data'] as List? ?? [];
      } else if (raw is List) {
        list = raw;
      } else {
        list = [];
      }

      final contacts = <OrgMemberContact>[];

      for (final item in list) {
        final m = item as Map<String, dynamic>;

        // ── Extract actor_id ─────────────────────────────────────────
        // The user embedded object has actor_id.
        final userMap = m['user'] as Map<String, dynamic>?;
        final actorId =
            userMap?['actor_id'] as String? ?? m['actor_id'] as String? ?? '';

        if (actorId.isEmpty) continue;
        if (actorId == currentUserId) continue; // skip self

        // ── Extract display name ─────────────────────────────────────
        // Try actor.display_name first (richest), then user.username, then member-level fields.
        final actorMap = userMap?['actor'] as Map<String, dynamic>?;
        final name = actorMap?['display_name'] as String? ??
            actorMap?['name'] as String? ??
            userMap?['username'] as String? ??
            m['name'] as String? ??
            '';

        if (name.isEmpty || _isUlid(name)) continue;

        // ── Extract role ─────────────────────────────────────────────
        final roleMap = m['org_role'] as Map<String, dynamic>?;
        final role = roleMap?['slug'] as String? ??
            roleMap?['name'] as String? ??
            m['role'] as String? ??
            'member';

        // Seed the name cache so all subsequent calls resolve correctly
        _nameCache[actorId] = name;

        contacts.add(OrgMemberContact(
          actorId: actorId,
          name: name,
          role: _normalizeRole(role),
        ));
      }

      debugPrint(
        '[fetchOrgMembers] orgId=$orgId loaded ${contacts.length} members, '
        'nameCache size=${_nameCache.length}',
      );

      return contacts;
    } on DioException catch (e) {
      debugPrint('[fetchOrgMembers] error: ${_msg(e)}');
      // Non-fatal — return empty list; form falls back to conversation-derived contacts
      return [];
    } catch (e) {
      debugPrint('[fetchOrgMembers] unexpected error: $e');
      return [];
    }
  }

  /// Normalise role slugs to a consistent display value.
  String _normalizeRole(String raw) {
    final r = raw.toLowerCase().trim();
    if (r.contains('admin') || r.contains('super')) return 'admin';
    if (r.contains('manager')) return 'manager';
    if (r.contains('officer')) return 'officer';
    if (r.contains('customer')) return 'customer';
    return r;
  }

  // ── CRUD ──────────────────────────────────────────────────

  @override
  Future<List<ConversationModel>> getAll() async {
    try {
      final dmFuture = _dio.get('$_base/conversations');
      final groupFuture = _dio.get('$_base/groups');
      final results = await Future.wait([dmFuture, groupFuture]);

      final dms = (results[0].data['data'] as List? ?? []).map((e) {
        final map = e as Map<String, dynamic>;
        _typeCache[map['id'] as String? ?? ''] = 'direct';
        return ConversationModel.fromJson(_normalizeDirect(map));
      }).toList();

      final groupRaw = results[1].data;
      final groupList = groupRaw is List
          ? groupRaw
          : (groupRaw is Map ? (groupRaw['data'] as List? ?? []) : <dynamic>[]);

      final groups = groupList.map((e) {
        final map = e as Map<String, dynamic>;
        _typeCache[map['id'] as String? ?? ''] = 'group';
        return ConversationModel.fromJson(_normalizeGroup(map));
      }).toList();

      final all = [...dms, ...groups];
      all.sort(
        (a, b) => (b.lastMessageAt ?? b.createdAt)
            .compareTo(a.lastMessageAt ?? a.createdAt),
      );
      return all;
    } on DioException catch (e) {
      throw ServerException(_msg(e), statusCode: e.response?.statusCode);
    }
  }

  @override
  Future<ConversationModel> getById(String id) async {
    try {
      final cachedType = _typeCache[id];
      final primaryScope = cachedType == 'group' ? 'groups' : 'conversations';
      final fallbackScope =
          primaryScope == 'groups' ? 'conversations' : 'groups';

      Map<String, dynamic> data;
      try {
        final r = await _dio.get('$_base/$primaryScope/$id');
        data = _unwrapResponse(r.data);
      } on DioException catch (e) {
        if (e.response?.statusCode == 404 && cachedType == null) {
          final r2 = await _dio.get('$_base/$fallbackScope/$id');
          data = _unwrapResponse(r2.data);
        } else {
          rethrow;
        }
      }

      final detectedType = _detectType(data);
      _typeCache[id] = detectedType;

      final normalized = detectedType == 'group'
          ? _normalizeGroup(data)
          : _normalizeDirect(data);

      final participantMaps =
          (normalized['participants'] as List).cast<Map<String, dynamic>>();
      await _enrichPresence(participantMaps);

      return ConversationModel.fromJson({
        ...normalized,
        'participants': participantMaps,
      });
    } on DioException catch (e) {
      throw ServerException(_msg(e), statusCode: e.response?.statusCode);
    }
  }

  @override
  Future<ConversationModel> create(Map<String, dynamic> data) async {
    try {
      final type = data['type'] as String? ?? 'direct';

      if (type == 'group') {
        final participants = data['participants'] as List<dynamic>? ?? [];
        final selfId = data['_currentUserId'] as String?;

        for (final p in participants) {
          if (p is Map<String, dynamic>) _cacheParticipantName(p);
        }

        final participantIds = participants
            .map((p) => (p as Map<String, dynamic>)['id'] as String?)
            .where((id) => id != null && id.isNotEmpty && id != selfId)
            .toList();

        final body = <String, dynamic>{
          'name': data['title'] ?? data['name'] ?? 'Group Chat',
          if (data['description'] != null) 'description': data['description'],
          'participant_ids': participantIds,
        };

        final r = await _dio.post('$_base/groups', data: body);
        final groupData = _unwrapResponse(r.data, wrapperKey: 'group');
        final newId = groupData['id'] as String? ?? '';
        _typeCache[newId] = 'group';
        return ConversationModel.fromJson(_normalizeGroup(groupData));
      } else {
        final participants = data['participants'] as List<dynamic>? ?? [];
        for (final p in participants) {
          if (p is Map<String, dynamic>) _cacheParticipantName(p);
        }

        final recipientId = data['recipient_actor_id'] as String? ??
            participants
                .map((p) => (p as Map<String, dynamic>)['id'] as String?)
                .where((id) => id != null && id.isNotEmpty)
                .firstOrNull;

        final body = <String, dynamic>{
          'recipient_actor_id': recipientId,
        };
        final r = await _dio.post('$_base/conversations', data: body);
        final conv = _unwrapResponse(r.data);
        final newId = conv['id'] as String? ?? '';
        _typeCache[newId] = 'direct';
        return ConversationModel.fromJson(_normalizeDirect(conv));
      }
    } on DioException catch (e) {
      throw ServerException(_msg(e), statusCode: e.response?.statusCode);
    }
  }

  @override
  Future<ConversationModel> update(String id, Map<String, dynamic> data) async {
    try {
      final scope = _scope(id);
      final r = await _dio.patch('$_base/$scope/$id', data: data);
      final unwrapped = _unwrapResponse(r.data);
      final normalized = _typeCache[id] == 'group'
          ? _normalizeGroup(unwrapped)
          : _normalizeDirect(unwrapped);
      return ConversationModel.fromJson(normalized);
    } on DioException catch (e) {
      throw ServerException(_msg(e), statusCode: e.response?.statusCode);
    }
  }

  @override
  Future<void> delete(String id) async {
    try {
      final scope = _scope(id);
      await _dio.delete('$_base/$scope/$id');
    } on DioException catch (e) {
      throw ServerException(_msg(e), statusCode: e.response?.statusCode);
    }
  }

  // ── Messages ──────────────────────────────────────────────

  @override
  Future<List<MessageModel>> getMessages(
    String convId, {
    int perPage = 50,
  }) async {
    try {
      final scope = _scope(convId);
      final r = await _dio.get(
        '$_base/$scope/$convId/messages',
        queryParameters: {'per_page': perPage},
      );
      final raw = r.data;
      final list =
          raw is Map ? (raw['data'] as List? ?? []) : (raw as List? ?? []);

      final messages = list.map((e) {
        final msgMap = e as Map<String, dynamic>;
        final senderId = msgMap['sender_actor_id'] as String? ??
            msgMap['sender_id'] as String? ??
            '';
        final rawSenderName = msgMap['sender_name'] as String?;
        msgMap['sender_name'] = _resolveName(rawSenderName, senderId);
        return MessageModel.fromJson(msgMap);
      }).toList();

      // API returns newest-first — reverse to chronological for UI
      return messages.reversed.toList();
    } on DioException catch (e) {
      throw ServerException(_msg(e), statusCode: e.response?.statusCode);
    }
  }

  @override
  Future<MessageModel> sendMessage({
    required String convId,
    required String content,
    String? imageUrl,
    String? replyToId,
    String? replyToSenderName,
    String? replyToContent,
    List<String>? mentionedUserIds,
    String? forwardedFromConvId,
    String? forwardedFromSenderName,
    int? voiceDurationSeconds,
  }) async {
    try {
      final scope = _scope(convId);
      String contentType = 'text';
      if (imageUrl != null) contentType = 'image';
      if (voiceDurationSeconds != null) contentType = 'audio';
      if (forwardedFromConvId != null) contentType = 'forwarded';

      final body = <String, dynamic>{
        'content': content,
        'content_type': contentType,
        'reply_to_id': replyToId,
        'forwarded_from_id': forwardedFromConvId,
      };

      final r = await _dio.post('$_base/$scope/$convId/messages', data: body);
      final msgData = _unwrapResponse(r.data);

      final senderId = msgData['sender_actor_id'] as String? ??
          msgData['sender_id'] as String? ??
          '';
      msgData['sender_name'] = _resolveName(
        msgData['sender_name'] as String?,
        senderId,
      );

      return MessageModel.fromJson(msgData);
    } on DioException catch (e) {
      throw ServerException(_msg(e), statusCode: e.response?.statusCode);
    }
  }

  @override
  Future<void> deleteMessage(String convId, String msgId) async {
    try {
      final scope = _msgScope(convId);
      await _dio.delete('$_base/messages/$scope/$msgId/everyone');
    } on DioException catch (e) {
      throw ServerException(_msg(e), statusCode: e.response?.statusCode);
    }
  }

  @override
  Future<void> markAsRead(String convId) async {
    try {
      final scope = _scope(convId);
      await _dio.post('$_base/$scope/$convId/read');
    } on DioException catch (e) {
      throw ServerException(_msg(e), statusCode: e.response?.statusCode);
    }
  }

  @override
  Future<void> addReaction(String convId, String msgId, String emoji) async {
    try {
      final scope = _msgScope(convId);
      await _dio.post(
        '$_base/messages/$scope/$msgId/react',
        data: {'emoji': emoji},
      );
    } on DioException catch (e) {
      throw ServerException(_msg(e), statusCode: e.response?.statusCode);
    }
  }

  @override
  Future<void> togglePin(String convId, String msgId) async {
    try {
      final scope = _msgScope(convId);
      await _dio.post('$_base/messages/$scope/$msgId/pin');
    } on DioException catch (e) {
      throw ServerException(_msg(e), statusCode: e.response?.statusCode);
    }
  }

  @override
  List<MessageModel> getPinnedMessages(String convId) => [];

  @override
  Future<void> toggleStar(String convId, String msgId) async {
    try {
      final scope = _msgScope(convId);
      await _dio.post('$_base/messages/$scope/$msgId/star');
    } on DioException catch (e) {
      throw ServerException(_msg(e), statusCode: e.response?.statusCode);
    }
  }

  @override
  List<MessageModel> getStarredMessages() => [];

  @override
  Future<void> editMessage(
    String convId,
    String msgId,
    String newContent,
  ) async {
    try {
      final scope = _msgScope(convId);
      await _dio.patch(
        '$_base/messages/$scope/$msgId',
        data: {'content': newContent},
      );
    } on DioException catch (e) {
      throw ServerException(_msg(e), statusCode: e.response?.statusCode);
    }
  }

  @override
  Future<List<ReadReceipt>> getReadReceipts(String convId, String msgId) async {
    try {
      final scope = _msgScope(convId);
      final r = await _dio.get('$_base/messages/$scope/$msgId/receipts');
      final data = r.data['receipts'] as List? ?? [];
      return data.map((e) {
        final actorId = e['actor_id'] as String? ?? '';
        return ReadReceipt(
          userId: actorId,
          userName: _resolveName(e['name'] as String?, actorId),
          readAt: DateTime.parse(e['read_at'] as String),
        );
      }).toList();
    } on DioException catch (e) {
      throw ServerException(_msg(e), statusCode: e.response?.statusCode);
    }
  }

  @override
  List<MessageModel> searchMessages(String convId, String query) => [];

  @override
  Future<void> closeConversation(String convId) async {
    try {
      final scope = _scope(convId);
      await _dio.post('$_base/$scope/$convId/close');
    } on DioException catch (e) {
      throw ServerException(_msg(e), statusCode: e.response?.statusCode);
    }
  }

  @override
  Future<void> reopenConversation(String convId) async {
    try {
      final scope = _scope(convId);
      await _dio.post('$_base/$scope/$convId/reopen');
    } on DioException catch (e) {
      throw ServerException(_msg(e), statusCode: e.response?.statusCode);
    }
  }

  @override
  Future<void> addParticipant(
    String convId,
    String pId,
    String name,
    String role,
  ) async {
    try {
      await _dio.post(
        '$_base/groups/$convId/participants',
        data: {'actor_id': pId},
      );
      if (name.isNotEmpty && !_isUlid(name)) {
        _nameCache[pId] = name;
      }
    } on DioException catch (e) {
      throw ServerException(_msg(e), statusCode: e.response?.statusCode);
    }
  }

  @override
  Future<void> removeParticipant(String convId, String pId, String name) async {
    try {
      await _dio.delete('$_base/groups/$convId/participants/$pId');
    } on DioException catch (e) {
      throw ServerException(_msg(e), statusCode: e.response?.statusCode);
    }
  }

  @override
  Future<int> broadcastMessage(List<String> convIds, String content) async {
    try {
      int sent = 0;
      for (final id in convIds) {
        final scope = _scope(id);
        await _dio.post(
          '$_base/$scope/$id/messages',
          data: {'content': content, 'content_type': 'text'},
        );
        sent++;
      }
      return sent;
    } on DioException catch (e) {
      throw ServerException(_msg(e), statusCode: e.response?.statusCode);
    }
  }

  @override
  Future<String> createPrivateFromGroup(
    String participantId,
    String participantName,
    String participantRole,
    String? message,
  ) async {
    try {
      if (participantName.isNotEmpty && !_isUlid(participantName)) {
        _nameCache[participantId] = participantName;
      }

      final r = await _dio.post(
        '$_base/conversations',
        data: {'recipient_actor_id': participantId},
      );
      final conv = _unwrapResponse(r.data);
      final convId = conv['id'] as String? ?? '';
      _typeCache[convId] = 'direct';

      if (message != null && message.isNotEmpty) {
        await _dio.post(
          '$_base/conversations/$convId/messages',
          data: {'content': message, 'content_type': 'text'},
        );
      }
      return convId;
    } on DioException catch (e) {
      throw ServerException(_msg(e), statusCode: e.response?.statusCode);
    }
  }

  // ── Error helper ──────────────────────────────────────────

  String _msg(DioException e) {
    final data = e.response?.data;
    if (data is Map<String, dynamic> && data['message'] is String) {
      return data['message'] as String;
    }
    return 'An error occurred. Please try again.';
  }
}
