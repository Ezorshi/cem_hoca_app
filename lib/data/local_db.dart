import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import '../models/user.dart';
import '../models/training_program.dart';
import 'dummy_data.dart';

class LocalDB with ChangeNotifier {
  static Future<void> initializeDummyData() async {
    try {
      final usersBox = Hive.box<User>('users');
      final programsBox = Hive.box<TrainingProgram>('programs');

      if (usersBox.isEmpty) {
        await usersBox.addAll(DummyData.dummyUsers);
      }

      if (programsBox.isEmpty) {
        await programsBox.addAll(DummyData.dummyPrograms);
      }
    } catch (e) {
      print("Dummy data yükleme hatası: $e");
    }
  }

  // Kullanıcı İşlemleri
  List<User> get allUsers => Hive.box<User>('users').values.toList();
  List<User> get athletes => allUsers.where((user) => user.role == 'athlete').toList();
  
  Box<User> get usersBox => Hive.box<User>('users');

  Future<void> addUser(User user) async {
    await Hive.box<User>('users').add(user);
    notifyListeners();
  }

  Future<void> deleteUser(String userId) async {
    final box = Hive.box<User>('users');
    final user = box.values.firstWhere((u) => u.id == userId);
    final index = box.values.toList().indexOf(user);
    await box.deleteAt(index);
    notifyListeners();
  }

  // Program İşlemleri
  List<TrainingProgram> get allPrograms => Hive.box<TrainingProgram>('programs').values.toList();
  
  TrainingProgram? getProgram(String id) {
    try {
      return Hive.box<TrainingProgram>('programs').values.firstWhere(
        (program) => program.id == id,
      );
    } catch (e) {
      return null;
    }
  }

  Future<void> addProgram(TrainingProgram program) async {
    await Hive.box<TrainingProgram>('programs').add(program);
    notifyListeners();
  }

  Future<void> assignProgramToAthlete(String athleteId, String programId) async {
    final box = Hive.box<User>('users');
    final user = box.values.firstWhere((u) => u.id == athleteId);
    final index = box.values.toList().indexOf(user);
    
    await box.putAt(index, User(
      id: user.id,
      username: user.username,
      password: user.password,
      role: user.role,
      assignedProgramId: programId,
    ));
    notifyListeners();
  }
}