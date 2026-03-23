import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../../employees/logic/employees_notifier.dart';
import '../../data/absence.dart';
import '../../logic/absences_notifier.dart';

class AbsenceFormPage extends ConsumerStatefulWidget {
  final Absence? absence;

  const AbsenceFormPage({super.key, this.absence});

  @override
  ConsumerState<AbsenceFormPage> createState() => _AbsenceFormPageState();
}

class _AbsenceFormPageState extends ConsumerState<AbsenceFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _noteController = TextEditingController();

  String? _selectedEmployeeId;
  AbsenceType _selectedType = AbsenceType.vacation;
  late DateTime _startDate;
  late DateTime _endDate;
  bool _isApproved = true;

  @override
  void initState() {
    super.initState();

    _selectedEmployeeId = widget.absence?.employeeId;
    _selectedType = widget.absence?.type ?? AbsenceType.vacation;
    _startDate = widget.absence?.startDate ?? DateTime.now();
    _endDate = widget.absence?.endDate ?? DateTime.now();
    _isApproved = widget.absence?.isApproved ?? true;
    _noteController.text = widget.absence?.note ?? '';
  }

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  String _typeLabel(AbsenceType type) {
    switch (type) {
      case AbsenceType.vacation:
        return 'Szabadság';
      case AbsenceType.sickLeave:
        return 'Táppénz';
      case AbsenceType.unpaidLeave:
        return 'Fizetés nélküli';
      case AbsenceType.other:
        return 'Egyéb';
    }
  }

  String _formatDate(DateTime date) {
    final year = date.year.toString().padLeft(4, '0');
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    return '$year.$month.$day';
  }

  DateTime _normalizeDate(DateTime date) {
    return DateTime(date.year, date.month, date.day);
  }

  bool _rangesOverlap(
    DateTime startA,
    DateTime endA,
    DateTime startB,
    DateTime endB,
  ) {
    final aStart = _normalizeDate(startA);
    final aEnd = _normalizeDate(endA);
    final bStart = _normalizeDate(startB);
    final bEnd = _normalizeDate(endB);

    return !aEnd.isBefore(bStart) && !bEnd.isBefore(aStart);
  }

  Absence? _findOverlappingAbsence(List<Absence> absences) {
    if (_selectedEmployeeId == null) return null;

    for (final absence in absences) {
      final isSameEmployee = absence.employeeId == _selectedEmployeeId;
      if (!isSameEmployee) continue;

      final isEditingSameRecord =
          widget.absence != null && absence.id == widget.absence!.id;
      if (isEditingSameRecord) continue;

      final overlaps = _rangesOverlap(
        _startDate,
        _endDate,
        absence.startDate,
        absence.endDate,
      );

      if (overlaps) {
        return absence;
      }
    }

    return null;
  }

  Future<void> _pickStartDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _startDate,
      firstDate: DateTime(2024),
      lastDate: DateTime(2100),
    );

    if (picked != null) {
      setState(() {
        _startDate = DateTime(picked.year, picked.month, picked.day);

        if (_endDate.isBefore(_startDate)) {
          _endDate = _startDate;
        }
      });
    }
  }

  Future<void> _pickEndDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _endDate.isBefore(_startDate) ? _startDate : _endDate,
      firstDate: _startDate,
      lastDate: DateTime(2100),
    );

    if (picked != null) {
      setState(() {
        _endDate = DateTime(picked.year, picked.month, picked.day);
      });
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedEmployeeId == null) return;

    if (_normalizeDate(_endDate).isBefore(_normalizeDate(_startDate))) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('A zárónap nem lehet korábbi, mint a kezdőnap.'),
        ),
      );
      return;
    }

    final absences = ref.read(absencesProvider);
    final overlappingAbsence = _findOverlappingAbsence(absences);

    if (overlappingAbsence != null) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Ehhez a dolgozóhoz már tartozik átfedő hiányzás '
            '(${_formatDate(overlappingAbsence.startDate)} - '
            '${_formatDate(overlappingAbsence.endDate)}).',
          ),
        ),
      );
      return;
    }

    final absence = Absence.create(
      id: widget.absence?.id ?? const Uuid().v4(),
      employeeId: _selectedEmployeeId!,
      startDate: DateTime(_startDate.year, _startDate.month, _startDate.day),
      endDate: DateTime(_endDate.year, _endDate.month, _endDate.day),
      type: _selectedType,
      note: _noteController.text.trim(),
      isApproved: _isApproved,
    );

    if (widget.absence != null) {
      absence.isarId = widget.absence!.isarId;
    }

    if (widget.absence == null) {
      await ref.read(absencesProvider.notifier).addAbsence(absence);
    } else {
      await ref.read(absencesProvider.notifier).updateAbsence(absence);
    }

    if (mounted) {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.absence != null;
    final employees = ref.watch(employeesProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Hiányzás szerkesztése' : 'Új hiányzás'),
      ),
      body: employees.isEmpty
          ? const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text(
                  'Hiányzás rögzítéséhez előbb vegyél fel legalább egy dolgozót.',
                  textAlign: TextAlign.center,
                ),
              ),
            )
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Form(
                key: _formKey,
                child: Column(
                  children: [
                    DropdownButtonFormField<String>(
                      initialValue: _selectedEmployeeId,
                      decoration: const InputDecoration(
                        labelText: 'Dolgozó',
                        border: OutlineInputBorder(),
                      ),
                      items: employees
                          .map(
                            (employee) => DropdownMenuItem<String>(
                              value: employee.id,
                              child: Text(employee.name),
                            ),
                          )
                          .toList(),
                      onChanged: (value) {
                        setState(() {
                          _selectedEmployeeId = value;
                        });
                      },
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Válassz dolgozót';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<AbsenceType>(
                      initialValue: _selectedType,
                      decoration: const InputDecoration(
                        labelText: 'Típus',
                        border: OutlineInputBorder(),
                      ),
                      items: AbsenceType.values
                          .map(
                            (type) => DropdownMenuItem(
                              value: type,
                              child: Text(_typeLabel(type)),
                            ),
                          )
                          .toList(),
                      onChanged: (value) {
                        if (value != null) {
                          setState(() {
                            _selectedType = value;
                          });
                        }
                      },
                    ),
                    const SizedBox(height: 12),
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Kezdőnap'),
                      subtitle: Text(_formatDate(_startDate)),
                      trailing: const Icon(Icons.calendar_today),
                      onTap: _pickStartDate,
                    ),
                    const Divider(),
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Zárónap'),
                      subtitle: Text(_formatDate(_endDate)),
                      trailing: const Icon(Icons.calendar_today),
                      onTap: _pickEndDate,
                    ),
                    const SizedBox(height: 12),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      value: _isApproved,
                      title: const Text('Jóváhagyott hiányzás'),
                      onChanged: (value) {
                        setState(() {
                          _isApproved = value;
                        });
                      },
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _noteController,
                      maxLines: 3,
                      decoration: const InputDecoration(
                        labelText: 'Megjegyzés',
                        border: OutlineInputBorder(),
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
