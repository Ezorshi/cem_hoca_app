import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import '../../data/local_db.dart';
import '../../models/user.dart';
import '../../models/training_program.dart';

class AthleteDetailScreen extends StatefulWidget {
  final User athlete;

  const AthleteDetailScreen({super.key, required this.athlete});

  @override
  State<AthleteDetailScreen> createState() => _AthleteDetailScreenState();
}

class _AthleteDetailScreenState extends State<AthleteDetailScreen> {
  final TextEditingController _mealController = TextEditingController();
  final ImagePicker _picker = ImagePicker();
  List<String> mealImages = [];
  List<String> meals = [];

  @override
  Widget build(BuildContext context) {
    final localDB = Provider.of<LocalDB>(context);
    final program = widget.athlete.assignedProgramId != null
        ? localDB.getProgram(widget.athlete.assignedProgramId!)
        : null;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.athlete.username),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () => _showSettingsDialog(context, widget.athlete, localDB),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Program Bilgileri
            if (program != null) ...[
              const Text('Atanmış Program', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(program.title, style: const TextStyle(fontWeight: FontWeight.bold)),
                      const SizedBox(height: 8),
                      Text(program.description),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
            ],
            
            // Program Ata Butonu
            Center(
              child: ElevatedButton.icon(
                icon: const Icon(Icons.assignment),
                label: const Text('Program Ata'),
                onPressed: () => _assignProgramDialog(context, widget.athlete, localDB),
              ),
            ),
            const SizedBox(height: 30),
            
            // Yemek Kayıtları
            const Text('Beslenme Kayıtları', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            
            // Yemek Fotoğrafları
            SizedBox(
              height: 120,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: mealImages.length,
                itemBuilder: (context, index) {
                  return Padding(
                    padding: const EdgeInsets.only(right: 8.0),
                    child: Image.network(mealImages[index], width: 100, height: 100, fit: BoxFit.cover),
                  );
                },
              ),
            ),
            const SizedBox(height: 10),
            
            // Yemek Ekleme Formu
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _mealController,
                    decoration: const InputDecoration(
                      labelText: 'Yediğiniz Yemek',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.camera_alt),
                  onPressed: () => _takeMealPhoto(context),
                ),
                IconButton(
                  icon: const Icon(Icons.send),
                  onPressed: () {
                    if (_mealController.text.isNotEmpty) {
                      setState(() {
                        meals.add(_mealController.text);
                        _mealController.clear();
                      });
                    }
                  },
                ),
              ],
            ),
            
            // Yemek Listesi
            ...meals.map((meal) => ListTile(
              leading: const Icon(Icons.fastfood),
              title: Text(meal),
            )).toList(),
          ],
        ),
      ),
    );
  }

  void _showSettingsDialog(BuildContext context, User athlete, LocalDB localDB) {
    final usernameController = TextEditingController(text: athlete.username);
    final passwordController = TextEditingController(text: athlete.password);

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Hesap Ayarları'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: usernameController,
                decoration: const InputDecoration(labelText: 'Yeni Kullanıcı Adı'),
              ),
              TextField(
                controller: passwordController,
                obscureText: true,
                decoration: const InputDecoration(labelText: 'Yeni Şifre'),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('İptal'),
            ),
            TextButton(
              onPressed: () {
                final updatedUser = User(
                  id: athlete.id,
                  username: usernameController.text,
                  password: passwordController.text,
                  role: athlete.role,
                  assignedProgramId: athlete.assignedProgramId,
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

  void _assignProgramDialog(BuildContext context, User athlete, LocalDB localDB) {
    String? selectedProgramId = athlete.assignedProgramId;

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Program Ata'),
          content: DropdownButtonFormField<String>(
            value: selectedProgramId,
            items: localDB.allPrograms.map((program) {
              return DropdownMenuItem<String>(
                value: program.id,
                child: Text(program.title),
              );
            }).toList(),
            onChanged: (value) => selectedProgramId = value,
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('İptal'),
            ),
            TextButton(
              onPressed: () {
                if (selectedProgramId != null) {
                  localDB.assignProgramToAthlete(athlete.id, selectedProgramId!);
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('${athlete.username} kullanıcısına program atandı')),
                  );
                }
              },
              child: const Text('Ata'),
            ),
          ],
        );
      },
    );
  }

  Future<void> _takeMealPhoto(BuildContext context) async {
    final image = await _picker.pickImage(source: ImageSource.camera);
    if (image != null) {
      // Burada resmi sunucuya gönderme kodu olacak
      // Şimdilik placeholder URL kullanıyoruz
      setState(() {
        mealImages.add('https://via.placeholder.com/150?text=Yemek+Foto');
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Fotoğraf Cem Hoca\'ya gönderildi')),
      );
    }
  }
}