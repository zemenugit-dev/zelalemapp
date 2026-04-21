import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

class AddNoteScreen extends StatefulWidget {
  const AddNoteScreen({super.key});

  @override
  State<AddNoteScreen> createState() => _AddNoteScreenState();
}

class _AddNoteScreenState extends State<AddNoteScreen> {
  final controller = TextEditingController();
  late Box box;

  @override
  void initState() {
    super.initState();
    box = Hive.box('notesBox');
  }

  void saveNote() {
    if (controller.text.trim().isNotEmpty) {
      box.add(controller.text.trim());
      Navigator.pop(context);
    }
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Add Note')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: controller,
              decoration: const InputDecoration(
                labelText: 'Enter note',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: saveNote,
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
  }
}