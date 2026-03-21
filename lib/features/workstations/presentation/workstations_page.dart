import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../logic/workstations_notifier.dart';
import 'workstation_form_page.dart';

class WorkstationsPage extends StatelessWidget {
  const WorkstationsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(body: WorkstationsView());
  }
}

class WorkstationsView extends ConsumerWidget {
  const WorkstationsView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final workstations = ref.watch(workstationsProvider);

    return Scaffold(
      body: workstations.isEmpty
          ? const Center(child: Text('Még nincsenek munkaállomások.'))
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: workstations.length,
              separatorBuilder: (_, _) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final workstation = workstations[index];

                return Card(
                  child: ListTile(
                    title: Text(workstation.name),
                    subtitle: Text(
                      'Rövid név: ${workstation.shortName.isEmpty ? "-" : workstation.shortName}\n'
                      'Létszám: ${workstation.requiredPeople}\n'
                      'Állapot: ${workstation.isActive ? "Aktív" : "Inaktív"}',
                    ),
                    isThreeLine: true,
                    trailing: IconButton(
                      icon: const Icon(Icons.delete_outline),
                      onPressed: () async {
                        final confirmed = await showDialog<bool>(
                          context: context,
                          builder: (context) {
                            return AlertDialog(
                              title: const Text('Munkaállomás törlése'),
                              content: Text(
                                'Biztosan törölni szeretnéd ezt a munkaállomást?\n\n${workstation.name}',
                              ),
                              actions: [
                                TextButton(
                                  onPressed: () {
                                    Navigator.of(context).pop(false);
                                  },
                                  child: const Text('Mégse'),
                                ),
                                FilledButton(
                                  onPressed: () {
                                    Navigator.of(context).pop(true);
                                  },
                                  child: const Text('Törlés'),
                                ),
                              ],
                            );
                          },
                        );

                        if (confirmed == true) {
                          await ref
                              .read(workstationsProvider.notifier)
                              .deleteWorkstation(workstation.id);

                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('${workstation.name} törölve'),
                              ),
                            );
                          }
                        }
                      },
                    ),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) =>
                              WorkstationFormPage(workstation: workstation),
                        ),
                      );
                    },
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const WorkstationFormPage()),
          );
        },
        icon: const Icon(Icons.add),
        label: const Text('Új állomás'),
      ),
    );
  }
}
