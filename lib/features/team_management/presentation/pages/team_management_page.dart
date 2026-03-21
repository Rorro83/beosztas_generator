import 'package:flutter/material.dart';
import '../../../employees/presentation/employees_page.dart';
import '../../../workstations/presentation/workstations_page.dart';
import 'absences_page.dart';

class TeamManagementPage extends StatelessWidget {
  const TeamManagementPage({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Team Management'),
          bottom: const TabBar(
            tabs: [
              Tab(icon: Icon(Icons.people_alt_outlined), text: 'Dolgozók'),
              Tab(icon: Icon(Icons.work_outline), text: 'Állomások'),
              Tab(icon: Icon(Icons.event_busy_outlined), text: 'Hiányzások'),
            ],
          ),
        ),
        body: const TabBarView(
          children: [EmployeesView(), WorkstationsView(), AbsencesPage()],
        ),
      ),
    );
  }
}
