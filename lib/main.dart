import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'My Study Planner',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      ),
      home: const MyHomePage(title: 'My Study Planner'),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key, required this.title});

  final String title;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  // LOGIC: Study goals stored in memory
  final List<Map<String, dynamic>> _goals = [
    {'subject': 'Mobile application development', 'hours': 2, 'done': false},
    {'subject': 'Dart programming language', 'hours': 3, 'done': false},
    {'subject': 'OOP', 'hours': 1, 'done': false},
  ];

  void _addSampleGoal() {
    setState(() {
      _goals.add({'subject': 'New Study Goal', 'hours': 1, 'done': false});
    });
  }

  void _toggleGoalCompletion(int index) {
    setState(() {
      _goals[index]['done'] = !(_goals[index]['done']);
    });
  }

  void _deleteGoal(int index) {
    setState(() {
      _goals.removeAt(index);
    });
  }

  @override
  Widget build(BuildContext context) {
    // STATIC: App bar
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: Text(widget.title),
      ),

      // STATIC: Goal cards
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.all(16),
            child: Text(
              'My Study Goals',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: _goals.length,
              itemBuilder: (context, index) {
                final goal = _goals[index];
                final isDone = goal['done'] as bool;
                return Card(
                  margin: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 4,
                  ),
                  child: ListTile(
                    leading: Checkbox(
                      value: isDone,
                      onChanged: (_) => _toggleGoalCompletion(index),
                    ),
                    title: Text(
                      goal['subject'] as String,
                      style: TextStyle(
                        decoration: isDone
                            ? TextDecoration.lineThrough
                            : TextDecoration.none,
                      ),
                    ),
                    subtitle: Text('${goal['hours']} hours'),
                    onTap: () => _toggleGoalCompletion(index),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete),
                      tooltip: 'Delete goal',
                      onPressed: () => _deleteGoal(index),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),

      // STATIC: Floating action button
      floatingActionButton: FloatingActionButton(
        onPressed: _addSampleGoal,
        tooltip: 'Add goal',
        child: const Icon(Icons.add),
      ),
    );
  }
}
