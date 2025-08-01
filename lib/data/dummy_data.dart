import '../models/user.dart';
import '../models/training_program.dart';

class DummyData {
  static List<User> get dummyUsers => [
    User(
      id: '1',
      username: 'cemhoca',
      password: 'admin123',
      role: 'admin',
    ),
    User(
      id: '2',
      username: 'sporcu1',
      password: 'sporcu123',
      role: 'athlete',
      assignedProgramId: '1',
    ),
  ];

  static List<TrainingProgram> get dummyPrograms => [
    TrainingProgram(
      id: '1',
      title: 'Temel Futbol Antrenmanı',
      description: 'Yeni başlayanlar için temel program',
      exercises: [
        Exercise(
          name: 'Isınma Koşusu',
          description: '10 dakika hafif tempo',
          sets: 1,
          reps: 1,
        ),
        Exercise(
          name: 'Top Süreme Drilleri',
          description: 'Koniler arasında top kontrolü',
          sets: 3,
          reps: 10,
        ),
      ],
      nutritionPlan: '''Kahvaltı: Yumurta + Tam tahıllı ekmek
Öğle: Tavuk + Bulgur pilavı
Akşam: Balık + Yeşil salata''',
    ),
  ];
}