import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:isar_community/isar.dart';

import '../../../core/database/isar_db.dart';
import '../data/absence.dart';

class AbsencesNotifier extends StateNotifier<List<Absence>> {
  AbsencesNotifier() : super([]) {
    loadAbsences();
  }

  Future<void> loadAbsences() async {
    final absences = await IsarDb.isar.absences.where().findAll();
    state = absences;
  }

  Future<void> addAbsence(Absence absence) async {
    await IsarDb.isar.writeTxn(() async {
      await IsarDb.isar.absences.putById(absence);
    });

    await loadAbsences();
  }

  Future<void> updateAbsence(Absence updatedAbsence) async {
    await IsarDb.isar.writeTxn(() async {
      await IsarDb.isar.absences.putById(updatedAbsence);
    });

    await loadAbsences();
  }

  Future<void> deleteAbsence(String id) async {
    await IsarDb.isar.writeTxn(() async {
      await IsarDb.isar.absences.deleteById(id);
    });

    await loadAbsences();
  }

  Future<void> clearAll() async {
    await IsarDb.isar.writeTxn(() async {
      await IsarDb.isar.absences.clear();
    });

    state = [];
  }
}

final absencesProvider = StateNotifierProvider<AbsencesNotifier, List<Absence>>(
  (ref) {
    return AbsencesNotifier();
  },
);
