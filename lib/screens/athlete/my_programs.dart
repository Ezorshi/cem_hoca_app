import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../data/local_db.dart';
import '../../models/training_program.dart';
import '../../models/user.dart';
import '../../widgets/program_card.dart';

class MyProgramsScreen extends StatelessWidget {
  final User user;
  
  const MyProgramsScreen({super.key, required this.user});

  @override
  Widget build(BuildContext context) {
    final localDB = Provider.of<LocalDB>(context);
    final program = user.assignedProgramId != null 
        ? localDB.getProgram(user.assignedProgramId!)
        : null;

    return program != null
        ? SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ProgramCard(program: program),
                const SizedBox(height: 24),
                const Text(
                  'Beslenme Planı',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.grey[100],
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    program.nutritionPlan ?? 'Beslenme planı henüz eklenmemiş',
                    style: const TextStyle(fontSize: 16),
                  ),
                ),
                const SizedBox(height: 24),
                const Text(
                  'Egzersiz Detayları',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),
                ...program.exercises.map((exercise) => Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          exercise.name,
                          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 8),
                        Text(exercise.description),
                        const SizedBox(height: 8),
                        Text(
                          '${exercise.sets} set x ${exercise.reps} tekrar',
                          style: const TextStyle(fontWeight: FontWeight.w500),
                        ),
                      ],
                    ),
                  ),
                )).toList(),
              ],
            ),
          )
        : const Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.fitness_center, size: 64, color: Colors.grey),
                SizedBox(height: 16),
                Text('Size atanmış bir program bulunmamaktadır', 
                     style: TextStyle(fontSize: 18)),
                SizedBox(height: 8),
                Text('Lütfen Cem Hoca ile iletişime geçin'),
              ],
            ),
          );
  }
}