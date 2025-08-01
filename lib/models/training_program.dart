import 'package:hive/hive.dart';

part 'training_program.g.dart';

@HiveType(typeId: 1)
class Exercise {
  @HiveField(0)
  final String name;
  
  @HiveField(1)
  final String description;
  
  @HiveField(2)
  final int sets;
  
  @HiveField(3)
  final int reps;

  Exercise({
    required this.name,
    required this.description,
    required this.sets,
    required this.reps,
  });
}

@HiveType(typeId: 2)
class TrainingProgram {
  @HiveField(0)
  final String id;
  
  @HiveField(1)
  final String title;
  
  @HiveField(2)
  final String description;
  
  @HiveField(3)
  final List<Exercise> exercises;
  
  @HiveField(4)
  final String? nutritionPlan;

  TrainingProgram({
    required this.id,
    required this.title,
    required this.description,
    required this.exercises,
    this.nutritionPlan,
  });
}