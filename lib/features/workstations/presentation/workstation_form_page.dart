import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../data/workstation.dart';
import '../logic/workstations_notifier.dart';

class WorkstationFormPage extends ConsumerStatefulWidget {
  final Workstation? workstation;

  const WorkstationFormPage({super.key, this.workstation});

  @override
  ConsumerState<WorkstationFormPage> createState() =>
      _WorkstationFormPageState();
}

class _WorkstationFormPageState extends ConsumerState<WorkstationFormPage> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _nameController;
  late final TextEditingController _shortNameController;
  late final TextEditingController _requiredPeopleController;

  bool _isActive = true;

  @override
  void initState() {
    super.initState();

    _nameController = TextEditingController(
      text: widget.workstation?.name ?? '',
    );

    _shortNameController = TextEditingController(
      text: widget.workstation?.shortName ?? '',
    );

    _requiredPeopleController = TextEditingController(
      text: widget.workstation?.requiredPeople.toString() ?? "1",
    );

    _isActive = widget.workstation?.isActive ?? true;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _shortNameController.dispose();
    _requiredPeopleController.dispose();
    super.dispose();
  }

  void _save() async {
    if (!_formKey.currentState!.validate()) return;

    final workstation = Workstation.create(
      id: widget.workstation?.id ?? const Uuid().v4(),
      name: _nameController.text.trim(),
      shortName: _shortNameController.text.trim(),
      requiredPeople: int.tryParse(_requiredPeopleController.text.trim()) ?? 1,
      isActive: _isActive,
      priority: widget.workstation?.priority ?? 1,
    );

    if (widget.workstation != null) {
      workstation.isarId = widget.workstation!.isarId;
    }

    if (widget.workstation == null) {
      await ref.read(workstationsProvider.notifier).addWorkstation(workstation);
    } else {
      await ref
          .read(workstationsProvider.notifier)
          .updateWorkstation(workstation);
    }

    if (mounted) {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.workstation != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          isEditing ? "Munkaállomás szerkesztése" : "Új munkaállomás",
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: "Név",
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return "Kötelező mező";
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _shortNameController,
                decoration: const InputDecoration(
                  labelText: "Rövid név",
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _requiredPeopleController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: "Szükséges létszám",
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              SwitchListTile(
                value: _isActive,
                title: const Text("Aktív munkaállomás"),
                onChanged: (value) {
                  setState(() {
                    _isActive = value;
                  });
                },
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: _save,
                  child: const Text("Mentés"),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
