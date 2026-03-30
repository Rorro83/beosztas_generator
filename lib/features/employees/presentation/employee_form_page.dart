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
  late final TextEditingController _codeController;

  late List<String> _allowedStations;
  late Map<String, int> _stationPreferences;

  bool _stationsExpanded = true;

  static const List<int> _preferenceSteps = [-2, -1, 0, 1, 2];

  @override
  void initState() {
    super.initState();

    _nameController = TextEditingController(text: widget.employee?.name ?? '');
    _codeController = TextEditingController(
      text: widget.employee?.employeeCode ?? '',
    );

    _allowedStations = List<String>.from(
      widget.employee?.allowedStations ?? [],
    );
    _stationPreferences = _buildPreferenceMap(widget.employee);
  }

  Map<String, int> _buildPreferenceMap(Employee? employee) {
    final map = <String, int>{};

    if (employee == null) return map;

    for (var i = 0; i < employee.stationPreferenceStationIds.length; i++) {
      final stationId = employee.stationPreferenceStationIds[i];
      final value = i < employee.stationPreferenceValues.length
          ? employee.stationPreferenceValues[i]
          : 0;
      map[stationId] = value.clamp(-2, 2);
    }

    return map;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _codeController.dispose();
    super.dispose();
  }

  void _toggleAllowedStation(String stationId, bool selected) {
    setState(() {
      if (selected) {
        if (!_allowedStations.contains(stationId)) {
          _allowedStations.add(stationId);
        }
        _stationPreferences.putIfAbsent(stationId, () => 0);
      } else {
        _allowedStations.remove(stationId);
        _stationPreferences.remove(stationId);
      }
    });
  }

  void _setPreference(String stationId, int value) {
    setState(() {
      _stationPreferences[stationId] = value.clamp(-2, 2);
    });
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    final sortedAllowedStations = List<String>.from(_allowedStations);

    final preferenceStationIds = <String>[];
    final preferenceValues = <int>[];

    for (final stationId in sortedAllowedStations) {
      preferenceStationIds.add(stationId);
      preferenceValues.add((_stationPreferences[stationId] ?? 0).clamp(-2, 2));
    }

    final employee = Employee.create(
      id: widget.employee?.id ?? const Uuid().v4(),
      name: _nameController.text.trim(),
      employeeCode: _codeController.text.trim(),
      isActive: true,
      allowedStations: sortedAllowedStations,
      maxAssignmentsPerWeek: widget.employee?.maxAssignmentsPerWeek ?? 5,
      minimumRestDays: widget.employee?.minimumRestDays ?? 0,
      stationPreferenceStationIds: preferenceStationIds,
      stationPreferenceValues: preferenceValues,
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

  String _preferenceLabel(int value) {
    switch (value) {
      case -2:
        return '-2';
      case -1:
        return '-1';
      case 0:
        return '0';
      case 1:
        return '1';
      case 2:
        return '2';
      default:
        return '0';
    }
  }

  String _preferenceDescription(int value) {
    switch (value) {
      case -2:
        return 'Csak akkor rakja ide, ha mást nem tud.';
      case -1:
        return 'Ritkábban kerüljön erre az állomásra.';
      case 0:
        return 'Normál beállítás.';
      case 1:
        return 'Gyakrabban kerüljön erre az állomásra.';
      case 2:
        return 'Egy nap akár kétszer is kiosztható ide.';
      default:
        return 'Normál beállítás.';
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
                controller: _codeController,
                textInputAction: TextInputAction.done,
                decoration: const InputDecoration(
                  labelText: 'Dolgozói kód',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              Card(
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(18),
                  side: BorderSide(
                    color: Theme.of(context).colorScheme.outlineVariant,
                  ),
                ),
                child: Theme(
                  data: Theme.of(
                    context,
                  ).copyWith(dividerColor: Colors.transparent),
                  child: ExpansionTile(
                    initiallyExpanded: _stationsExpanded,
                    onExpansionChanged: (value) {
                      setState(() {
                        _stationsExpanded = value;
                      });
                    },
                    title: const Text(
                      'Engedélyezett állomások',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                    subtitle: const Text(
                      'Válaszd ki, mely állomásokra mehet a dolgozó, és állítsd be a súlyozást.',
                    ),
                    childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                    children: [
                      if (workstations.isEmpty)
                        const Padding(
                          padding: EdgeInsets.only(top: 8),
                          child: Align(
                            alignment: Alignment.centerLeft,
                            child: Text(
                              'Még nincsenek felvéve munkaállomások.',
                            ),
                          ),
                        )
                      else ...[
                        const SizedBox(height: 8),
                        const Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            'Súlyozás jelentése:',
                            style: TextStyle(fontWeight: FontWeight.w600),
                          ),
                        ),
                        const SizedBox(height: 8),
                        const Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            '-2: csak akkor rakja oda, ha mást nem tud',
                          ),
                        ),
                        const SizedBox(height: 4),
                        const Align(
                          alignment: Alignment.centerLeft,
                          child: Text('-1: ritkábban kerüljön oda'),
                        ),
                        const SizedBox(height: 4),
                        const Align(
                          alignment: Alignment.centerLeft,
                          child: Text('0: normál'),
                        ),
                        const SizedBox(height: 4),
                        const Align(
                          alignment: Alignment.centerLeft,
                          child: Text('1: gyakrabban kerüljön oda'),
                        ),
                        const SizedBox(height: 4),
                        const Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            '2: egy nap akár kétszer is kiosztható oda',
                          ),
                        ),
                        const SizedBox(height: 16),
                        ...workstations.map((station) {
                          final isAllowed = _allowedStations.contains(
                            station.id,
                          );
                          final currentValue =
                              (_stationPreferences[station.id] ?? 0).clamp(
                                -2,
                                2,
                              );

                          return Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: Theme.of(context)
                                    .colorScheme
                                    .surfaceContainerHighest
                                    .withValues(alpha: 0.45),
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  CheckboxListTile(
                                    contentPadding: EdgeInsets.zero,
                                    controlAffinity:
                                        ListTileControlAffinity.leading,
                                    value: isAllowed,
                                    title: Text(
                                      station.name,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    subtitle:
                                        station.shortName.trim().isNotEmpty
                                        ? Text('Kód: ${station.shortName}')
                                        : null,
                                    onChanged: (value) {
                                      _toggleAllowedStation(
                                        station.id,
                                        value ?? false,
                                      );
                                    },
                                  ),
                                  if (isAllowed) ...[
                                    const SizedBox(height: 8),
                                    Wrap(
                                      spacing: 8,
                                      runSpacing: 8,
                                      children: _preferenceSteps.map((value) {
                                        final selected = currentValue == value;

                                        return ChoiceChip(
                                          label: Text(_preferenceLabel(value)),
                                          selected: selected,
                                          onSelected: (_) {
                                            _setPreference(station.id, value);
                                          },
                                        );
                                      }).toList(),
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      _preferenceDescription(currentValue),
                                      style: Theme.of(
                                        context,
                                      ).textTheme.bodySmall,
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          );
                        }),
                      ],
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
