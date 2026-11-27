import 'package:hive_flutter/hive_flutter.dart';
import 'package:material_ui/material_ui.dart';

class HomeScreen extends StatefulWidget {
  const new({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  Box? todoBox;
  final TextEditingController _controller = TextEditingController();

  @override
  void initState() {
    Hive.openBox('todoBox').then((box) {
      setState(() {
        todoBox = box;
      });
    });
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Hive Demo')),
      body: buildList(),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          addDialog();
        },
        child: Icon(Icons.add),
      ),
    );
  }

  Future<void> addDialog() {
    return showDialog(
      context: context,
      builder: (context) {
        String newTodo = '';
        return AlertDialog(
          title: const Text('Add Todo'),
          content: TextField(
            onChanged: (value) {
              newTodo = value;
            },
            decoration: const InputDecoration(hintText: 'Enter todo'),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                if (newTodo.isNotEmpty) {
                  todoBox!.add({
                    'title': newTodo,
                    'time': DateTime.now().toIso8601String(),
                    'isDone': false,
                  });
                }
                Navigator.of(context).pop();
              },
              child: const Text('Add'),
            ),
          ],
        );
      },
    );
  }

  Future<void> editDialog(int index, String title) {
    return showDialog(
      context: context,
      builder: (context) {
        String newTodo = title;
        return AlertDialog(
          title: const Text('Edit Todo'),
          content: TextField(
            controller: TextEditingController(text: title),
            onChanged: (value) {
              newTodo = value;
            },
            decoration: InputDecoration(hintText: "Edit todo"),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                if (newTodo.isNotEmpty) {
                  todoBox!.putAt(index, {
                    'title': newTodo,
                    'time': DateTime.now().toIso8601String(),
                  });
                }
                Navigator.of(context).pop();
              },
              child: const Text('Save'),
            ),
          ],
        );
      },
    );
  }

  Widget buildList() {
    if (todoBox == null) {
      return const Center(child: CircularProgressIndicator());
    } else {
      return ValueListenableBuilder(
        valueListenable: todoBox!.listenable(),
        builder: (context, box, widget) {
          return ListView.builder(
            itemCount: todoBox!.keys.length,
            itemBuilder: (context, index) {
              final todo = todoBox!.getAt(index);

              return ListTile(
                title: Text(todo['title']),
                subtitle: Text(todo['time']),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.edit),
                      onPressed: () {
                        editDialog(index, todo['title']);
                      },
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete),
                      onPressed: () {
                        todoBox!.deleteAt(index);
                      },
                    ),
                  ],
                ),
              );
            },
          );
        },
      );
    }
  }
}
