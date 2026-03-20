import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:isar_community/isar.dart';

import '../../../core/database/isar_db.dart';
import '../data/workstation.dart';

class WorkstationsNotifier extends StateNotifier<List<Workstation>> {
  WorkstationsNotifier() : super([]) {
    loadWorkstations();
  }

  Future<void> loadWorkstations() async {
    final workstations = await IsarDb.isar.workstations.where().findAll();
    state = workstations;
  }

  Future<void> addWorkstation(Workstation workstation) async {
    await IsarDb.isar.writeTxn(() async {
      await IsarDb.isar.workstations.putById(workstation);
    });

    await loadWorkstations();
  }

  Future<void> updateWorkstation(Workstation updatedWorkstation) async {
    await IsarDb.isar.writeTxn(() async {
      await IsarDb.isar.workstations.putById(updatedWorkstation);
    });

    await loadWorkstations();
  }

  Future<void> deleteWorkstation(String id) async {
    await IsarDb.isar.writeTxn(() async {
      await IsarDb.isar.workstations.deleteById(id);
    });

    await loadWorkstations();
  }

  Future<void> clearAll() async {
    await IsarDb.isar.writeTxn(() async {
      await IsarDb.isar.workstations.clear();
    });

    state = [];
  }
}

final workstationsProvider =
    StateNotifierProvider<WorkstationsNotifier, List<Workstation>>((ref) {
      return WorkstationsNotifier();
    });
