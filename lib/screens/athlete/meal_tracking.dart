import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

class MealTrackingScreen extends StatefulWidget {
  const MealTrackingScreen({super.key});

  @override
  State<MealTrackingScreen> createState() => _MealTrackingScreenState();
}

class _MealTrackingScreenState extends State<MealTrackingScreen> {
  final TextEditingController _mealController = TextEditingController();
  final ImagePicker _picker = ImagePicker();
  List<String> mealImages = [];
  List<String> meals = [];

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Beslenme Takibi',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 20),
          const Text(
            'Yemek Fotoğraflarınız',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),
          
          // Yemek Fotoğrafları
          SizedBox(
            height: 120,
            child: mealImages.isEmpty
                ? const Center(child: Text('Henüz fotoğraf eklenmedi'))
                : ListView.builder(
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
          const SizedBox(height: 20),
          
          // Yemek Ekleme Formu
          const Text(
            'Yeni Yemek Ekle',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),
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
                onPressed: () => _takeMealPhoto(),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ElevatedButton(
            onPressed: () {
              if (_mealController.text.isNotEmpty) {
                setState(() {
                  meals.add(_mealController.text);
                  _mealController.clear();
                });
              }
            },
            child: const Text('Kaydet ve Gönder'),
          ),
          const SizedBox(height: 20),
          
          // Yemek Listesi
          const Text(
            'Yemek Geçmişiniz',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),
          ...meals.map((meal) => Card(
            child: ListTile(
              leading: const Icon(Icons.fastfood),
              title: Text(meal),
              trailing: mealImages.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.photo),
                      onPressed: () => _showMealPhoto(),
                    )
                  : null,
            ),
          )).toList(),
        ],
      ),
    );
  }

  Future<void> _takeMealPhoto() async {
    final XFile? image = await _picker.pickImage(source: ImageSource.camera);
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

  void _showMealPhoto() {
    if (mealImages.isNotEmpty) {
      showDialog(
        context: context,
        builder: (context) {
          return AlertDialog(
            content: Image.network(mealImages.first),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Kapat'),
              ),
            ],
          );
        },
      );
    }
  }
}