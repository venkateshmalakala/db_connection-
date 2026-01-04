import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;


class TodoPage extends StatefulWidget {
  const TodoPage({super.key});

  @override
  State<TodoPage> createState() => _TodoPageState();
}

class _TodoPageState extends State<TodoPage> {
  List tasks = [];
  bool loading = false;

  // 🔹 FETCH TASKS FROM DB
  Future<void> fetchTasks() async {
    setState(() => loading = true);

    final url = Uri.parse("http://localhost:7000/api/task/data");

    try {
      final response = await http.get(url);
      final decoded = jsonDecode(response.body);

      setState(() {
        tasks = decoded["data"];
      });
    } catch (e) {
      debugPrint("Fetch error: $e");
    }

    setState(() => loading = false);
  }

  // 🔹 ADD TASK TO DB
  Future<void> addTask(String title, String desc, String time) async {
    final url = Uri.parse("http://localhost:7000/api/task/add");

    try {
      final response = await http.post(
        url,
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "title": title,
          "description": desc,
          "endDate": time,
        }),
      );

      debugPrint("ADD STATUS: ${response.statusCode}");
    } catch (e) {
      debugPrint("Add error: $e");
    }
  }

  // 🔹 FAB DIALOG
  void _showAddTaskDialog() {
    final titleCtrl = TextEditingController();
    final descCtrl = TextEditingController();
    TimeOfDay? selectedTime;

    showDialog(
      context: context,
      builder: (_) {
        return AlertDialog(
          title: const Text("Add Task"),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: titleCtrl,
                decoration: const InputDecoration(labelText: "Task Title"),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: descCtrl,
                decoration:
                    const InputDecoration(labelText: "Task Description"),
              ),
              const SizedBox(height: 15),
              ElevatedButton(
                onPressed: () async {
                  selectedTime = await showTimePicker(
                    context: context,
                    initialTime: TimeOfDay.now(),
                  );
                },
                child: const Text("Pick Time"),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Cancel"),
            ),
            ElevatedButton(
              onPressed: () async {
                if (titleCtrl.text.isNotEmpty && selectedTime != null) {
                  await addTask(
                    titleCtrl.text,
                    descCtrl.text,
                    selectedTime!.format(context),
                  );

                  Navigator.pop(context);
                  fetchTasks(); 
                }
              },
              child: const Text("Save"),
            ),
          ],
        );
      },
    );
  }

  @override
  void initState() {
    super.initState();
    fetchTasks(); 
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Todo App"),
        centerTitle: true,
        backgroundColor: Colors.blueGrey,
      ),

      
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : tasks.isEmpty
              ? const Center(child: Text("No tasks found"))
              : ListView.builder(
                  itemCount: tasks.length,
                  itemBuilder: (context, index) {
                    final task = tasks[index];

                    return Card(
                      margin: const EdgeInsets.all(8),
                      child: ListTile(
                        title: Text(task["title"]),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(task["description"]),
                            const SizedBox(height: 4),
                            Text(
                              "End Time: ${task["endDate"]}",
                              style: const TextStyle(fontSize: 12),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),

      
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddTaskDialog,
        child: const Icon(Icons.add),
      ),
    );
  }
}
