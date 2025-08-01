import 'package:flutter/material.dart';
import '../../models/user.dart';
import 'my_programs.dart';
import 'meal_tracking.dart';

class AthletePanel extends StatelessWidget {
  final User user;
  
  const AthletePanel({super.key, required this.user});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: Text('Hoş geldiniz, ${user.username}'),
          bottom: const TabBar(
            tabs: [
              Tab(icon: Icon(Icons.fitness_center), text: 'Programım'),
              Tab(icon: Icon(Icons.video_library), text: 'Eğitimler'),
              Tab(icon: Icon(Icons.restaurant), text: 'Beslenme Takip'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            MyProgramsScreen(user: user),
            const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.video_library, size: 64, color: Colors.blue),
                  SizedBox(height: 16),
                  Text('Eğitim Videoları', style: TextStyle(fontSize: 24)),
                  SizedBox(height: 8),
                  Text('Bu bölüm yakında aktif olacaktır'),
                ],
              ),
            ),
            const MealTrackingScreen(),
          ],
        ),
      ),
    );
  }
}