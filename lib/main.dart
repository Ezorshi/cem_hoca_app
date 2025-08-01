import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:provider/provider.dart';
import 'models/user.dart';
import 'models/training_program.dart';
import 'screens/auth_screen.dart';
import 'data/local_db.dart';
import 'data/dummy_data.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  try {
    await Hive.initFlutter();
    Hive.registerAdapter(UserAdapter());
    Hive.registerAdapter(TrainingProgramAdapter());
    await Hive.openBox<User>('users');
    await Hive.openBox<TrainingProgram>('programs');
    
    runApp(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => LocalDB()),
        ],
        child: const MyApp(),
      ),
    );
    
    // Arka planda dummy verileri yükle
    WidgetsBinding.instance.addPostFrameCallback((_) {
      LocalDB.initializeDummyData();
    });
  } catch (e) {
    print("Başlatma hatası: $e");
    runApp(const MaterialApp(
      home: Scaffold(body: Center(child: Text("Uygulama başlatılamadı!"))),
    ));
  }
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Cem Hoca App',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.blue,
        visualDensity: VisualDensity.adaptivePlatformDensity,
      ),
      home: AuthScreen(), // const kaldırıldı
    );
  }
}