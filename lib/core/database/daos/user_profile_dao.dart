import 'package:drift/drift.dart';

import 'package:macrolab/core/database/app_database.dart';
import 'package:macrolab/core/database/tables/user_profiles.dart';

part 'user_profile_dao.g.dart';

/// Data access object for reading and persisting the active [UserProfile].
@DriftAccessor(tables: <Type>[UserProfiles])
class UserProfileDao extends DatabaseAccessor<AppDatabase>
    with _$UserProfileDaoMixin {
  UserProfileDao(super.db);

  SimpleSelectStatement<$UserProfilesTable, UserProfile> _activeProfileQuery() {
    return select(userProfiles)
      ..orderBy(<OrderingTerm Function($UserProfilesTable)>[
        ($UserProfilesTable tbl) => OrderingTerm.asc(tbl.id),
      ])
      ..limit(1);
  }

  /// Observes the active user profile, emitting `null` before onboarding.
  Stream<UserProfile?> watchProfile() {
    return _activeProfileQuery().watchSingleOrNull();
  }

  /// Fetches the active user profile once, or `null` if not yet created.
  Future<UserProfile?> getProfile() {
    return _activeProfileQuery().getSingleOrNull();
  }

  /// Inserts a new user profile or updates the existing active profile row.
  Future<int> upsertProfile(UserProfilesCompanion entry) async {
    final UserProfile? existing = await getProfile();
    final UserProfilesCompanion stamped = entry.updatedAt.present
        ? entry
        : entry.copyWith(updatedAt: Value<DateTime>(DateTime.now()));

    if (existing == null) {
      return into(userProfiles).insert(stamped);
    }

    final int targetId = stamped.id.present ? stamped.id.value : existing.id;
    await (update(userProfiles)
          ..where(($UserProfilesTable tbl) => tbl.id.equals(targetId)))
        .write(stamped.copyWith(id: Value<int>(targetId)));
    return targetId;
  }
}
