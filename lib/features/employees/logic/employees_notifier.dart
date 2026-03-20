import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:isar_community/isar.dart';

import '../../../core/database/isar_db.dart';
import '../data/employee.dart';

class EmployeesNotifier extends StateNotifier<List<Employee>> {
  EmployeesNotifier() : super([]) {
    loadEmployees();
  }

  Future<void> loadEmployees() async {
    final employees = await IsarDb.isar.employees.where().findAll();
    state = employees;
  }

  Future<void> addEmployee(Employee employee) async {
    await IsarDb.isar.writeTxn(() async {
      await IsarDb.isar.employees.putById(employee);
    });

    await loadEmployees();
  }

  Future<void> updateEmployee(Employee updatedEmployee) async {
    await IsarDb.isar.writeTxn(() async {
      await IsarDb.isar.employees.putById(updatedEmployee);
    });

    await loadEmployees();
  }

  Future<void> deleteEmployee(String id) async {
    await IsarDb.isar.writeTxn(() async {
      await IsarDb.isar.employees.deleteById(id);
    });

    await loadEmployees();
  }

  Future<void> clearAll() async {
    await IsarDb.isar.writeTxn(() async {
      await IsarDb.isar.employees.clear();
    });

    state = [];
  }
}

final employeesProvider =
    StateNotifierProvider<EmployeesNotifier, List<Employee>>((ref) {
      return EmployeesNotifier();
    });
