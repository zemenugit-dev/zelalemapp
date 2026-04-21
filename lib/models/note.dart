import 'package:hive/hive.dart';

// ይህ ፋይል በ build_runner አማካኝነት የሚፈጠር ነው
part 'note.g.dart'; 

@HiveType(typeId: 0)
class Note extends HiveObject {
  @HiveField(0)
  String title;

  @HiveField(1)
  String content;

  @HiveField(2)
  DateTime createdAt;

  @HiveField(3)
  bool isLocked;

  @HiveField(4) // ይህ አዲሱ ለፓስወርድ የሚሆን ቦታ ነው
  String? password;

  Note({
    required this.title, 
    required this.content, 
    required this.createdAt,
    this.isLocked = false,
    this.password,
  });
}