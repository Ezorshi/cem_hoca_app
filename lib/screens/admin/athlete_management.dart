import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import 'package:provider/provider.dart';
import '../../data/local_db.dart';
import '../../models/user.dart';
import '../../models/training_program.dart';
import 'athlete_detail_screen.dart';

class AthleteManagementScreen extends StatefulWidget {
  const AthleteManagementScreen({super.key});

  @override
  State<AthleteManagementScreen> createState() => _AthleteManagementScreenState();
}

class _AthleteManagementScreenState extends State<AthleteManagementScreen> {
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final localDB = Provider.of<LocalDB>(context);
    final athletes = localDB.athletes;
    final programs = localDB.allPrograms;

    return Column(
      children: [
        Expanded(
          child: ListView.builder(
            itemCount: athletes.length,
            itemBuilder: (context, index) {
              final athlete = athletes[index];
              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                child: ListTile(
                  title: Text(athlete.username),
                  subtitle: Text(athlete.assignedProgramId != null 
                      ? "Program: ${localDB.getProgram(athlete.assignedProgramId!)?.title ?? 'Bilinmiyor'}" 
                      : 'Program atanmamış'),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => AthleteDetailScreen(athlete: athlete),
                      ),
                    );
                  },
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.edit),
                        onPressed: () => _showEditDialog(context, athlete, localDB, programs),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete, color: Colors.red),
                        onPressed: () => localDB.deleteUser(athlete.id),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(16.0),
          child: ElevatedButton.icon(
            onPressed: () => _showAddDialog(context, localDB),
            icon: const Icon(Icons.person_add),
            label: const Text('Yeni Sporcu Ekle'),
          ),
        ),
      ],
    );
  }

  void _showAddDialog(BuildContext context, LocalDB localDB) {
    _usernameController.clear();
    _passwordController.clear();

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Yeni Sporcu Ekle'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: _usernameController,
                decoration: const InputDecoration(labelText: 'Kullanıcı Adı'),
              ),
              TextField(
                controller: _passwordController,
                obscureText: true,
                decoration: const InputDecoration(labelText: 'Şifre'),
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
                final newUser = User(
                  id: DateTime.now().millisecondsSinceEpoch.toString(),
                  username: _usernameController.text,
                  password: _passwordController.text,
                  role: 'athlete',
                );
                localDB.addUser(newUser);
                Navigator.pop(context);
              },
              child: const Text('Ekle'),
            ),
          ],
        );
      },
    );
  }

  void _showEditDialog(BuildContext context, User athlete, LocalDB localDB, List<TrainingProgram> programs) {
    _usernameController.text = athlete.username;
    _passwordController.text = athlete.password;
    String? selectedProgramId = athlete.assignedProgramId;

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Sporcu Düzenle'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: _usernameController,
                  decoration: const InputDecoration(labelText: 'Kullanıcı Adı'),
                ),
                TextField(
                  controller: _passwordController,
                  obscureText: true,
                  decoration: const InputDecoration(labelText: 'Şifre'),
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  value: selectedProgramId,
                  items: programs.map((program) {
                    return DropdownMenuItem<String>(
                      value: program.id,
                      child: Text(program.title),
                    );
                  }).toList(),
                  onChanged: (value) => selectedProgramId = value,
                  decoration: const InputDecoration(labelText: 'Program Seçin'),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('İptal'),
            ),
            ElevatedButton(
              onPressed: () {
                final updatedUser = User(
                  id: athlete.id,
                  username: _usernameController.text,
                  password: _passwordController.text,
                  role: athlete.role,
                  assignedProgramId: selectedProgramId,
                );
                
                // Kullanıcıyı güncelle
                final box = localDB.usersBox;
                final index = box.values.toList().indexWhere((u) => u.id == athlete.id);
                if (index != -1) {
                  box.putAt(index, updatedUser);
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Bilgiler güncellendi')),
                  );
                }
              },
              child: const Text('Kaydet'),
            ),
          ],
        );
      },
    );
  }
}