import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../data/local_db.dart';
import '../../models/training_program.dart';
import '../../widgets/program_card.dart';

class ProgramManagementScreen extends StatelessWidget {
  const ProgramManagementScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final localDB = Provider.of<LocalDB>(context);
    final programs = localDB.allPrograms;

    return Column(
      children: [
        Expanded(
          child: ListView.builder(
            itemCount: programs.length,
            itemBuilder: (context, index) => ProgramCard(program: programs[index]),
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(16.0),
          child: ElevatedButton.icon(
            onPressed: () => _showAddProgramDialog(context, localDB),
            icon: const Icon(Icons.add),
            label: const Text('Yeni Program Ekle'),
          ),
        ),
      ],
    );
  }

  void _showAddProgramDialog(BuildContext context, LocalDB localDB) {
    final titleController = TextEditingController();
    final descController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Yeni Program Oluştur'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: titleController,
                decoration: const InputDecoration(labelText: 'Program Adı'),
              ),
              TextField(
                controller: descController,
                decoration: const InputDecoration(labelText: 'Açıklama'),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('İptal'),
            ),
            ElevatedButton(
              onPressed: () {
                final newProgram = TrainingProgram(
                  id: DateTime.now().millisecondsSinceEpoch.toString(),
                  title: titleController.text,
                  description: descController.text,
                  exercises: [],
                );
                localDB.addProgram(newProgram);
                Navigator.pop(context);
              },
              child: const Text('Oluştur'),
            ),
          ],
        );
      },
    );
  }
}