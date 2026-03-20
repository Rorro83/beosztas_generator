import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../workstations/logic/workstations_notifier.dart';
import '../data/employee.dart';
import '../logic/employees_notifier.dart';

class EmployeeFormPage extends ConsumerStatefulWidget {
  final Employee? employee;

  const EmployeeFormPage({super.key, this.employee});

  @override
  ConsumerState<EmployeeFormPage> createState() => _EmployeeFormPageState();
}

class _EmployeeFormPageState extends ConsumerState<EmployeeFormPage> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _nameController;
  late final TextEditingController _shortNameController;
  late final TextEditingController _codeController;

  bool _isActive = true;

  late List<String> _allowedStations;
  late List<String> _blockedStations;
  late List<String> _preferredStations;
  late List<String> _nonPreferredStations;

  @override
  void initState() {
    super.initState();

    _nameController = TextEditingController(text: widget.employee?.name ?? '');
    _shortNameController = TextEditingController(
      text: widget.employee?.shortName ?? '',
    );
    _codeController = TextEditingController(
      text: widget.employee?.employeeCode ?? '',
    );

    _isActive = widget.employee?.isActive ?? true;
    _allowedStations = List<String>.from(
      widget.employee?.allowedStations ?? [],
    );
    _blockedStations = List<String>.from(
      widget.employee?.blockedStations ?? [],
    );
    _preferredStations = List<String>.from(
      widget.employee?.preferredStations ?? [],
    );
    _nonPreferredStations = List<String>.from(
      widget.employee?.nonPreferredStations ?? [],
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _shortNameController.dispose();
    _codeController.dispose();
    super.dispose();
  }

  void _toggleAllowedStation(String stationId, bool selected) {
    setState(() {
      if (selected) {
        if (!_allowedStations.contains(stationId)) {
          _allowedStations.add(stationId);
        }
        _blockedStations.remove(stationId);
      } else {
        _allowedStations.remove(stationId);
      }
    });
  }

  void _toggleBlockedStation(String stationId, bool selected) {
    setState(() {
      if (selected) {
        if (!_blockedStations.contains(stationId)) {
          _blockedStations.add(stationId);
        }
        _allowedStations.remove(stationId);
      } else {
        _blockedStations.remove(stationId);
      }
    });
  }

  void _togglePreferredStation(String stationId, bool selected) {
    setState(() {
      if (selected) {
        if (!_preferredStations.contains(stationId)) {
          _preferredStations.add(stationId);
        }
        _nonPreferredStations.remove(stationId);
      } else {
        _preferredStations.remove(stationId);
      }
    });
  }

  void _toggleNonPreferredStation(String stationId, bool selected) {
    setState(() {
      if (selected) {
        if (!_nonPreferredStations.contains(stationId)) {
          _nonPreferredStations.add(stationId);
        }
        _preferredStations.remove(stationId);
      } else {
        _nonPreferredStations.remove(stationId);
      }
    });
  }

  void _save() async {
    if (!_formKey.currentState!.validate()) return;

    final employee = Employee.create(
      id: widget.employee?.id ?? const Uuid().v4(),
      name: _nameController.text.trim(),
      shortName: _shortNameController.text.trim(),
      employeeCode: _codeController.text.trim(),
      isActive: _isActive,
      allowedStations: _allowedStations,
      blockedStations: _blockedStations,
      preferredStations: _preferredStations,
      nonPreferredStations: _nonPreferredStations,
      maxAssignmentsPerWeek: widget.employee?.maxAssignmentsPerWeek ?? 5,
      minimumRestDays: widget.employee?.minimumRestDays ?? 0,
    );

    if (widget.employee != null) {
      employee.isarId = widget.employee!.isarId;
    }

    if (widget.employee == null) {
      await ref.read(employeesProvider.notifier).addEmployee(employee);
    } else {
      await ref.read(employeesProvider.notifier).updateEmployee(employee);
    }

    if (mounted) {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.employee != null;
    final workstations = ref.watch(workstationsProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Dolgozó szerkesztése' : 'Új dolgozó'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _nameController,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  labelText: 'Név',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'A név kötelező';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _shortNameController,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  labelText: 'Rövid név',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _codeController,
                textInputAction: TextInputAction.done,
                decoration: const InputDecoration(
                  labelText: 'Dolgozói kód',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                value: _isActive,
                title: const Text('Aktív dolgozó'),
                onChanged: (value) {
                  setState(() => _isActive = value);
                },
              ),
              const SizedBox(height: 16),

              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: workstations.isEmpty
                      ? const Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Engedélyezett állomások',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            SizedBox(height: 8),
                            Text('Még nincsenek felvéve munkaállomások.'),
                          ],
                        )
                      : Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Engedélyezett állomások',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 8),
                            const Text(
                              'Ha üresen hagyod, a dolgozó minden nem tiltott állomásra mehet.',
                            ),
                            const SizedBox(height: 12),
                            ...workstations.map(
                              (station) => CheckboxListTile(
                                contentPadding: EdgeInsets.zero,
                                value: _allowedStations.contains(station.id),
                                title: Text(station.name),
                                subtitle: station.shortName.isNotEmpty
                                    ? Text('Rövid név: ${station.shortName}')
                                    : null,
                                onChanged: (value) {
                                  _toggleAllowedStation(
                                    station.id,
                                    value ?? false,
                                  );
                                },
                              ),
                            ),
                          ],
                        ),
                ),
              ),

              const SizedBox(height: 16),

              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: workstations.isEmpty
                      ? const Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Tiltott állomások',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            SizedBox(height: 8),
                            Text('Még nincsenek felvéve munkaállomások.'),
                          ],
                        )
                      : Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Tiltott állomások',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 8),
                            const Text(
                              'Az itt megjelölt állomásokra a dolgozó nem kerülhet beosztásra.',
                            ),
                            const SizedBox(height: 12),
                            ...workstations.map(
                              (station) => CheckboxListTile(
                                contentPadding: EdgeInsets.zero,
                                value: _blockedStations.contains(station.id),
                                title: Text(station.name),
                                subtitle: station.shortName.isNotEmpty
                                    ? Text('Rövid név: ${station.shortName}')
                                    : null,
                                onChanged: (value) {
                                  _toggleBlockedStation(
                                    station.id,
                                    value ?? false,
                                  );
                                },
                              ),
                            ),
                          ],
                        ),
                ),
              ),

              const SizedBox(height: 16),

              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: workstations.isEmpty
                      ? const Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Preferált állomások',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            SizedBox(height: 8),
                            Text('Még nincsenek felvéve munkaállomások.'),
                          ],
                        )
                      : Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Preferált állomások',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 8),
                            const Text(
                              'Az itt megjelölt állomások előnyt kapnak a pontozásban.',
                            ),
                            const SizedBox(height: 12),
                            ...workstations.map(
                              (station) => CheckboxListTile(
                                contentPadding: EdgeInsets.zero,
                                value: _preferredStations.contains(station.id),
                                title: Text(station.name),
                                subtitle: station.shortName.isNotEmpty
                                    ? Text('Rövid név: ${station.shortName}')
                                    : null,
                                onChanged: (value) {
                                  _togglePreferredStation(
                                    station.id,
                                    value ?? false,
                                  );
                                },
                              ),
                            ),
                          ],
                        ),
                ),
              ),

              const SizedBox(height: 16),

              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: workstations.isEmpty
                      ? const Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Nem preferált állomások',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            SizedBox(height: 8),
                            Text('Még nincsenek felvéve munkaállomások.'),
                          ],
                        )
                      : Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Nem preferált állomások',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 8),
                            const Text(
                              'Az itt megjelölt állomások hátrébb kerülnek a pontozásban.',
                            ),
                            const SizedBox(height: 12),
                            ...workstations.map(
                              (station) => CheckboxListTile(
                                contentPadding: EdgeInsets.zero,
                                value: _nonPreferredStations.contains(
                                  station.id,
                                ),
                                title: Text(station.name),
                                subtitle: station.shortName.isNotEmpty
                                    ? Text('Rövid név: ${station.shortName}')
                                    : null,
                                onChanged: (value) {
                                  _toggleNonPreferredStation(
                                    station.id,
                                    value ?? false,
                                  );
                                },
                              ),
                            ),
                          ],
                        ),
                ),
              ),

              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: _save,
                  child: const Text('Mentés'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
