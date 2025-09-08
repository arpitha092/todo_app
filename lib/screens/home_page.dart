import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final SupabaseClient supabase = Supabase.instance.client;
  final TextEditingController _taskController = TextEditingController();

  Future<void> addTask() async {
    final user = supabase.auth.currentUser;
    if (user == null) return;

    final title = _taskController.text.trim();
    if (title.isEmpty) return;

    await supabase.from('tasks').insert({
      'title': title,
      'user_id': user.id,
      'is_done': false,
    });

    _taskController.clear();
    fetchTasks(); // Refresh after adding
  }

  List<Map<String, dynamic>> tasks = [];

  Future<void> fetchTasks() async {
    final user = supabase.auth.currentUser;
    if (user == null) return;

    final response = await supabase
        .from('tasks')
        .select()
        .eq('user_id', user.id)
        .order('created_at', ascending: false);

    setState(() {
      tasks = List<Map<String, dynamic>>.from(response);
    });
  }

  Future<void> deleteTask(int id) async {
    await supabase.from('tasks').delete().eq('id', id);
    fetchTasks();
  }

  Future<void> toggleTask(int id, bool isDone) async {
    await supabase.from('tasks').update({'is_done': !isDone}).eq('id', id);
    fetchTasks();
  }

  @override
  void initState() {
    super.initState();
    fetchTasks();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('To-Do List')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _taskController,
                    decoration: const InputDecoration(
                      hintText: 'Enter task',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                ElevatedButton(onPressed: addTask, child: const Text('Add')),
              ],
            ),
          ),
          Expanded(
            child: tasks.isEmpty
                ? const Center(child: Text('No tasks yet!'))
                : ListView.builder(
                    itemCount: tasks.length,
                    itemBuilder: (context, index) {
                      final task = tasks[index];
                      return ListTile(
                        leading: Checkbox(
                          value: task['is_done'],
                          onChanged: (_) =>
                              toggleTask(task['id'], task['is_done']),
                        ),
                        title: Text(
                          task['title'],
                          style: TextStyle(
                            decoration: task['is_done']
                                ? TextDecoration.lineThrough
                                : TextDecoration.none,
                          ),
                        ),
                        trailing: IconButton(
                          icon: const Icon(Icons.delete, color: Colors.red),
                          onPressed: () => deleteTask(task['id']),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
