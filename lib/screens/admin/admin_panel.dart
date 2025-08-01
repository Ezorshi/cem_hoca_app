import 'package:flutter/material.dart';
import 'athlete_management.dart';
import 'program_management.dart';

class AdminPanel extends StatelessWidget {
  const AdminPanel({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Admin Paneli'),
          bottom: const TabBar(
            tabs: [
              Tab(icon: Icon(Icons.people), text: 'Sporcular'),
              Tab(icon: Icon(Icons.fitness_center), text: 'Programlar'),
            ],
          ),
        ),
        body: const TabBarView(
          children: [
            AthleteManagementScreen(),
            ProgramManagementScreen(),
          ],
        ),
      ),
    );
  }
}