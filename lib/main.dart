import 'package:material_ui/material_ui.dart';

// Entry point: Flutter starts the application with MyApp.
void main() {
  runApp(const MyApp());
}

// STATIC: Root widget that defines the app title and visual theme.
class MyApp extends StatelessWidget {
  const MyApp({super.key});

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

// STATIC: Reusable card used by the summary row.
class SummaryCard extends StatelessWidget {
  const SummaryCard({super.key, required this.label, required this.value});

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
            Text('$value', style: Theme.of(context).textTheme.headlineSmall),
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

class AddGoalScreen extends StatefulWidget {
  const AddGoalScreen({super.key});

  @override
  State<AddGoalScreen> createState() => _AddGoalScreenState();
}

class _AddGoalScreenState extends State<AddGoalScreen> {
  final TextEditingController _subjectController = TextEditingController();
  final TextEditingController _hoursController = TextEditingController();

  String? _errorMessage;

  // LOGIC: Release both controllers when this screen is removed.
  @override
  void dispose() {
    _subjectController.dispose();
    _hoursController.dispose();
    super.dispose();
  }

  // LOGIC: Validate the input, then return the new goal to the previous screen.
  void _saveGoal() {
    final subject = _subjectController.text.trim();
    final hours = int.tryParse(_hoursController.text.trim());

    // LOGIC: Keep the user on this screen until both values are valid.
    if (subject.isEmpty || hours == null || hours <= 0) {
      setState(() {
        _errorMessage = 'Please enter valid subject and hours.';
      });
      return;
    }

    // LOGIC: Navigator.push receives this Map as its result.
    Navigator.pop(context, {'subject': subject, 'hours': hours});
  }

  @override
  Widget build(BuildContext context) {
    // STATIC: Form screen with fields for the goal subject and planned hours.
    return Scaffold(
      appBar: AppBar(title: const Text(' Add Study Goal')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // LOGIC: Controllers capture the text that _saveGoal validates.
            TextField(
              controller: _subjectController,
              decoration: const InputDecoration(labelText: 'Subject'),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _hoursController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Hours'),
            ),
            // LOGIC: Display validation feedback only after an invalid save attempt.
            if (_errorMessage != null) ...[
              const SizedBox(height: 12),
              Text(_errorMessage!, style: const TextStyle(color: Colors.red)),
            ],
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _saveGoal,
              child: const Text('Save Goal'),
            ),
          ],
        ),
      ),
    );
  }
}

// STATIC: State holder for the main screen.
class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key, required this.title});

  final String title;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  // LOGIC: Each goal is stored as a Map until database persistence is added.
  final List<Map<String, dynamic>> _goals = [
    {'subject': 'Mobile application development', 'hours': 2, 'done': false},
    {'subject': 'Dart programming language', 'hours': 3, 'done': false},
    {'subject': 'OOP', 'hours': 1, 'done': false},
  ];

  // LOGIC: Opens the form and adds its returned goal to the in-memory list.
  Future<void> _openAddGoalScreen() async {
    final result = await Navigator.push<Map<String, dynamic>>(
      context,
      MaterialPageRoute(builder: (context) => const AddGoalScreen()),
    );
    if (result == null) {
      return;
    }
    setState(() {
      _goals.add({
        'subject': result['subject'] as String,
        'hours': result['hours'] as int,
        'done': false,
      });
    });
  }

  // LOGIC: Switches the selected goal between completed and not completed.
  void _toggleGoalCompletion(int index) {
    setState(() {
      _goals[index]['done'] = !(_goals[index]['done']);
    });
  }

  // LOGIC: Removes the goal at the selected list index.
  void _deleteGoal(int index) {
    setState(() {
      _goals.removeAt(index);
    });
  }

  // LOGIC: Adds every goal's planned hours to calculate the total.
  int get _totalHours {
    return _goals.fold<int>(0, (sum, goal) => sum + (goal['hours'] as int));
  }

  // LOGIC: Filters completed goals and returns their count.
  int get _completedGoals {
    return _goals.where((goal) => goal['done'] as bool).length;
  }

  // LOGIC: Remaining goals are the goals that are not completed.
  int get _remainingGoals {
    return _goals.length - _completedGoals;
  }

  @override
  Widget build(BuildContext context) {
    // STATIC: Page structure and app bar.
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: Text(widget.title),
      ),

      // STATIC: Goal cards
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // STATIC: Screen heading.
          const Padding(
            padding: EdgeInsets.all(16),
            child: Text(
              'My Study Goals',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
          ),
          // LOGIC: Summary values are recalculated whenever setState rebuilds the page.
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: Row(
              children: [
                Expanded(
                  child: SummaryCard(label: 'Total hours', value: _totalHours),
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
          // LOGIC: Shows an empty message or builds one card per goal.
          Expanded(
            child: _goals.isEmpty
                ? const Center(
                    child: Text(
                      'No study goals yet. Tap + to add one!',
                      textAlign: TextAlign.center,
                    ),
                  )
                // LOGIC: ListView.builder creates cards only for visible list items.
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
                            onChanged: (_) => _toggleGoalCompletion(index),
                          ),
                          // LOGIC: A completed subject is shown with a line through it.
                          title: Text(
                            goal['subject'] as String,
                            style: TextStyle(
                              decoration: isDone
                                  ? TextDecoration.lineThrough
                                  : TextDecoration.none,
                            ),
                          ),
                          subtitle: Text('${goal['hours']} hours'),
                          // LOGIC: Tapping the card also changes the completion state.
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

      // STATIC: Button for opening the Phase 4 add-goal screen.
      floatingActionButton: FloatingActionButton(
        onPressed: _openAddGoalScreen,
        tooltip: 'Add goal',
        child: const Icon(Icons.add),
      ),
    );
  }
}
