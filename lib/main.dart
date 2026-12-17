import 'package:material_ui/material_ui.dart';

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

class SummaryCard extends StatelessWidget {
  const SummaryCard({
    super.key,
    required this.label,
    required this.value,
  });

  final String label;
  final int value;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '$value',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 4),
            Text(
              label,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),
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

  // LOGICS; CALCULATE TOTAL PLANNNED Hours
  int get _totalHours {
    return _goals.fold<int>(
      0,
      (sum, goal) => sum + (goal['hours'] as int),
    );
  }

  //LOGIC: count completed goals
  int get _completedGoals {
    return _goals.where((goal) => goal['done'] as bool).length;
  }

  // LOGIC: count remaining goals
  int get _remainingGoals {
    return _goals.length - _completedGoals;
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
          // LOGIC: Summary values update whenever the goal list changes
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: Row(
              children: [
                Expanded(
                  child: SummaryCard(
                    label: 'Total hours',
                    value: _totalHours,
                  ),
                ),
                Expanded(
                  child: SummaryCard(
                    label: 'Completed',
                    value: _completedGoals,
                  ),
                ),
                Expanded(
                  child: SummaryCard(
                    label: 'Remaining',
                    value: _remainingGoals,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: _goals.isEmpty
                ? const Center(
                    child: Text(
                      'No study goals yet. Tap + to add one!',
                      textAlign: TextAlign.center,
                    ),
                  )
                : ListView.builder(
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
                            onChanged: (_) =>
                                _toggleGoalCompletion(index),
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
