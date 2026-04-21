import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/note.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String searchQuery = "";

  @override
  Widget build(BuildContext context) {
    var notesBox = Hive.box('notesBox');

    return Scaffold(
      backgroundColor: const Color(0xFFF3F4F9), // ዘመናዊ ለስላሳ ቀለም
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
        title: const Text(
          'ማስታወሻዎቼ',
          style: TextStyle(color: Colors.black87, fontWeight: FontWeight.w900, fontSize: 26),
        ),
        centerTitle: false,
      ),
      body: Column(
        children: [
          // ዘመናዊ የፍለጋ ሳጥን (Search Bar)
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(15),
                boxShadow: [
                  BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 5))
                ],
              ),
              child: TextField(
                decoration: const InputDecoration(
                  hintText: "ማስታወሻ ይፈልጉ...",
                  prefixIcon: Icon(Icons.search, color: Colors.blueAccent),
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.symmetric(vertical: 15),
                ),
                onChanged: (val) => setState(() => searchQuery = val.toLowerCase()),
              ),
            ),
          ),
          
          Expanded(
            child: ValueListenableBuilder(
              valueListenable: notesBox.listenable(),
              builder: (context, Box box, _) {
                final notes = box.values.where((note) {
                  final n = note as Note;
                  return n.title.toLowerCase().contains(searchQuery) || n.content.toLowerCase().contains(searchQuery);
                }).toList().reversed.toList();

                if (notes.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.note_add_outlined, size: 80, color: Colors.grey.shade300),
                        const SizedBox(height: 10),
                        const Text("ምንም ማስታወሻ የለም", style: TextStyle(color: Colors.grey)),
                      ],
                    ),
                  );
                }

                return ListView.builder(
                  itemCount: notes.length,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemBuilder: (context, index) {
                    final note = notes[index] as Note;
                    String formattedDate = "${note.createdAt.day}/${note.createdAt.month}/${note.createdAt.year}";

                    return Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: Colors.white),
                        boxShadow: [
                          BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 8, offset: const Offset(0, 4))
                        ],
                      ),
                      child: ListTile(
                        contentPadding: const EdgeInsets.all(12),
                        title: Text(
                          note.title,
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const SizedBox(height: 5),
                            Text(
                              note.isLocked ? "🔒 ይህ ማስታወሻ በይለፍ ቃል ተቆልፏል" : note.content,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(color: Colors.grey.shade600, fontSize: 14),
                            ),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                Icon(Icons.calendar_today, size: 12, color: Colors.grey.shade400),
                                const SizedBox(width: 4),
                                Text(formattedDate, style: TextStyle(fontSize: 12, color: Colors.grey.shade400)),
                              ],
                            ),
                          ],
                        ),
                        trailing: CircleAvatar(
                          backgroundColor: note.isLocked ? Colors.orange.withOpacity(0.1) : Colors.blue.withOpacity(0.1),
                          child: Icon(
                            note.isLocked ? Icons.lock : Icons.lock_open,
                            color: note.isLocked ? Colors.orange : Colors.blueAccent,
                            size: 20,
                          ),
                        ),
                        onTap: () => _handleNoteTap(context, note),
                        onLongPress: () => _showOptions(context, note),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddDialog(context, notesBox),
        backgroundColor: Colors.blueAccent,
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text("አዲስ ማስታወሻ", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      ),
    );
  }

  // --- Logic Functions (አልተቀየሩም፣ UI ብቻ ተሻሽሏል) ---

  void _handleNoteTap(BuildContext context, Note note) {
    if (note.isLocked) {
      _askPasswordToOpen(context, note);
    } else {
      _viewAndEditNote(context, note);
    }
  }

  void _confirmDelete(BuildContext context, Note note) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text("እርግጠኛ ነዎት?"),
        content: const Text("ይህ ማስታወሻ ሲጠፋ ተመልሶ አይገኝም።"),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("አይ")),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red.shade50, elevation: 0),
            onPressed: () {
              note.delete();
              Navigator.pop(context);
            },
            child: const Text("አጥፋ", style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  void _showOptions(BuildContext context, Note note) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(25))),
      builder: (context) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(width: 40, height: 5, decoration: BoxDecoration(color: Colors.grey.shade300, borderRadius: BorderRadius.circular(10))),
            const SizedBox(height: 20),
            ListTile(
              leading: Icon(note.isLocked ? Icons.lock_open : Icons.lock, color: Colors.blueAccent),
              title: Text(note.isLocked ? "ቁልፍ ክፈት" : "በይለፍ ቃል ቆልፍ"),
              onTap: () {
                Navigator.pop(context);
                if (note.isLocked) { _askPasswordToOpen(context, note); } 
                else { _lockNoteWithPassword(context, note); }
              },
            ),
            ListTile(
              leading: const Icon(Icons.delete_outline, color: Colors.red),
              title: const Text("አጥፋ", style: TextStyle(color: Colors.red)),
              onTap: () {
                Navigator.pop(context);
                _confirmDelete(context, note);
              },
            ),
          ],
        ),
      ),
    );
  }

  void _lockNoteWithPassword(BuildContext context, Note note) {
    final passController = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
        title: const Text("ደህንነት"),
        content: TextField(
          controller: passController,
          obscureText: true,
          decoration: InputDecoration(
            hintText: "ፓስወርድ (ቢያንስ 4 ቁምፊ)",
            filled: true,
            fillColor: Colors.grey.shade100,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide.none),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("ተመለስ")),
          ElevatedButton(
            onPressed: () {
              if (passController.text.length < 4) {
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("ፓስወርዱ በጣም አጭር ነው!")));
              } else {
                setState(() { note.password = passController.text; note.isLocked = true; note.save(); });
                Navigator.pop(context);
              }
            },
            child: const Text("ቆልፍ"),
          ),
        ],
      ),
    );
  }

  void _askPasswordToOpen(BuildContext context, Note note) {
    final passController = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
        title: const Icon(Icons.lock, size: 40, color: Colors.orange),
        content: TextField(
          controller: passController,
          obscureText: true,
          textAlign: TextAlign.center,
          decoration: InputDecoration(
            hintText: "Password",
            filled: true,
            fillColor: Colors.grey.shade100,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide.none),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("ተመለስ")),
          ElevatedButton(
            onPressed: () {
              if (passController.text == note.password) {
                Navigator.pop(context);
                _viewAndEditNote(context, note);
              } else {
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("የተሳሳተ ፓስወርድ!")));
              }
            },
            child: const Text("ክፈት"),
          ),
        ],
      ),
    );
  }

  void _viewAndEditNote(BuildContext context, Note note) {
    final tController = TextEditingController(text: note.title);
    final cController = TextEditingController(text: note.content);
    String formattedDate = "${note.createdAt.day}/${note.createdAt.month}/${note.createdAt.year}";

    showDialog(
      context: context,
      builder: (context) => Scaffold( // ለሙሉ ገጽ Editing እንዲመች
        backgroundColor: Colors.white,
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0,
          leading: IconButton(icon: const Icon(Icons.arrow_back, color: Colors.black), onPressed: () => Navigator.pop(context)),
          actions: [
            if (note.isLocked)
              IconButton(
                icon: const Icon(Icons.lock_open, color: Colors.red),
                onPressed: () { setState(() { note.isLocked = false; note.password = null; note.save(); }); Navigator.pop(context); },
              ),
            TextButton(
              onPressed: () { note.title = tController.text; note.content = cController.text; note.save(); Navigator.pop(context); },
              child: const Text("አስቀምጥ", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            ),
          ],
        ),
        body: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextField(
                controller: tController,
                style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                decoration: const InputDecoration(border: InputBorder.none, hintText: "ርዕስ"),
              ),
              Text(formattedDate, style: const TextStyle(color: Colors.grey, fontSize: 12)),
              const Divider(height: 30),
              Expanded(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  child: TextField(
                    controller: cController,
                    maxLines: null,
                    style: const TextStyle(fontSize: 18, height: 1.5),
                    decoration: const InputDecoration(border: InputBorder.none, hintText: "መጻፍ ይጀምሩ..."),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showAddDialog(BuildContext context, Box box) {
    final tController = TextEditingController();
    final cController = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
        title: const Text("አዲስ ማስታወሻ"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: tController, decoration: const InputDecoration(hintText: "ርዕስ")),
            const SizedBox(height: 10),
            TextField(controller: cController, decoration: const InputDecoration(hintText: "ዝርዝር..."), maxLines: 5),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("ተው")),
          ElevatedButton(
            onPressed: () {
              if (tController.text.isNotEmpty || cController.text.isNotEmpty) {
                box.add(Note(title: tController.text, content: cController.text, createdAt: DateTime.now()));
                Navigator.pop(context);
              }
            },
            child: const Text("አስቀምጥ"),
          )
        ],
      ),
    );
  }
}