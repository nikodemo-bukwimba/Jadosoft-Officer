// app_database.dart
// ─────────────────────────────────────────────────────────────
// Jado Lite — Customer App
// Central Drift database for local caching.
//
// Scope:
//   Caches API responses for offline/fast-startup use.
//   NOT used for auth credentials (those stay in
//   flutter_secure_storage). Remote API always wins.
//
// Tables:
//   cached_profiles  — customer profile snapshot per user email
//   cache_entries    — generic TTL metadata (any feature)
//
// DAOs:
//   ProfileCacheDao  — profile read/write/delete
//
// Future tables to add when needed:
//   order_drafts     — offline order draft storage
//   cached_products  — catalogue cache for offline browsing
//   cached_messages  — last N conversation messages per chat
//
// Schema version:
//   Bump [schemaVersion] and add a migration step in [migration]
//   whenever a table definition changes.
//
// Regenerate after changes:
//   flutter pub run build_runner build --delete-conflicting-outputs
// ─────────────────────────────────────────────────────────────

import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import 'tables/cached_profiles_table.dart';
import 'tables/cache_entries_table.dart';
import 'profile_cache_dao.dart';

part 'app_database.g.dart';

@DriftDatabase(
  tables: [CachedProfiles, CacheEntries],
  daos: [ProfileCacheDao],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  @override
  int get schemaVersion => 3;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) => m.createAll(),
        onUpgrade: (m, from, to) async {
          // v1 → v2: added CachedActors (admin — now removed)
          // v2 → v3: removed CachedDashboardStats + CachedActors
          //          for customer app — drop if they exist
          if (from < 3) {
            try {
              await customStatement('DROP TABLE IF EXISTS cached_actors');
              await customStatement(
                  'DROP TABLE IF EXISTS cached_dashboard_stats');
            } catch (_) {}
          }
        },
      );
}

// ── Connection factory ──────────────────────────────────────
// NativeDatabase.createInBackground keeps SQLite off the UI thread.

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final dbFolder = await getApplicationDocumentsDirectory();
    final file = File(p.join(dbFolder.path, 'jado_cache.sqlite'));
    return NativeDatabase.createInBackground(file);
  });
}