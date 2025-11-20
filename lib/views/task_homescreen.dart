import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/task_model.dart';
import '../viewmodels/task_providers.dart';

class TaskHomeScreen extends ConsumerStatefulWidget {
  const TaskHomeScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<TaskHomeScreen> createState() => _TaskHomeScreenState();
}

class _TaskHomeScreenState extends ConsumerState<TaskHomeScreen> {
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _descController = TextEditingController();

  final String userEmail = "";
  String userId = "1";
  final _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();

    ref.read(taskViewModelProvider.notifier).loadTasks(userEmail, userId);
  }

  void showShareTaskSheet(BuildContext context, Task task) {
    final _emailController = TextEditingController();

    showModalBottomSheet(
      context: context,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Share Task",
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 12),

              TextField(
                controller: _emailController,
                decoration: InputDecoration(
                  labelText: "Enter email",
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.emailAddress,
              ),

              SizedBox(height: 20),
              ElevatedButton(
                onPressed: () async {
                  final email = _emailController.text.trim();

                  if (email.isEmpty) return;

                  final updatedTask = task.copyWith(
                    sharedWith: [email, userId],
                  );

                  await ref
                      .read(taskViewModelProvider.notifier)
                      .updateTask(updatedTask);

                  Navigator.pop(context);
                  // TODO save or share with backend
                },
                child: Text("Share"),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final tasks = ref.watch(taskViewModelProvider);

    return Scaffold(
      appBar: AppBar(title: const Text("TODO List")),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Form(
              key: _formKey,
              child: Column(
                children: [
                  TextFormField(
                    controller: _titleController,
                    decoration: const InputDecoration(labelText: "Title"),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return "Please enter title";
                      }
                      return null;
                    },
                  ),
                  TextFormField(
                    controller: _descController,
                    decoration: const InputDecoration(labelText: "Description"),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return "Please enter description";
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 8),

                  ElevatedButton(
                    onPressed: () async {
                      if (!_formKey.currentState!.validate()) return;

                      final task = Task(
                        userId: userId,
                        title: _titleController.text,
                        description: _descController.text,
                        sharedWith: [userId, ""],
                      );

                      await ref
                          .read(taskViewModelProvider.notifier)
                          .addTask(task);

                      _titleController.clear();
                      _descController.clear();
                    },
                    child: const Text("Add Task"),
                  ),
                ],
              ),
            ),
          ),

          const Divider(),

          // List of tasks
          Expanded(
            child: tasks.isEmpty
                ? const Center(child: Text("No tasks found"))
                : ListView.builder(
                    itemCount: tasks.length,
                    itemBuilder: (context, index) {
                      final task = tasks[index];

                      return ListTile(
                        title: Text(task.title),
                        subtitle: Text(task.description),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Checkbox(
                              value: task.completed,
                              onChanged: (val) async {
                                task.completed = val ?? false;
                                await ref
                                    .read(taskViewModelProvider.notifier)
                                    .updateTask(task);
                              },
                            ),

                            IconButton(
                              icon: const Icon(Icons.share),
                              onPressed: () {
                                showShareTaskSheet(context, task);
                              },
                            ),

                            IconButton(
                              icon: const Icon(Icons.delete, color: Colors.red),
                              onPressed: () async {
                                await ref
                                    .read(taskViewModelProvider.notifier)
                                    .deleteTask(task); // 🔥 delete call
                              },
                            ),
                          ],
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
