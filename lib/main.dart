import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:material_ui/material_ui.dart';
import 'package:sqflite/sqflite.dart' show databaseFactory;
import 'package:sqflite_common_ffi_web/sqflite_ffi_web.dart'
    show databaseFactoryFfiWeb;

import 'database_helper.dart';

// Entry point: Flutter starts the application with MyApp.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  if (kIsWeb) {
    databaseFactory = databaseFactoryFfiWeb;
  }

  String? databaseStartupError;
  try {
    await DatabaseHelper.instance.database;
  } catch (error) {
    databaseStartupError = error.toString();
  }

  runApp(MyApp(databaseStartupError: databaseStartupError));
}

// STATIC: Root widget that defines the app title and visual theme.
class MyApp extends StatelessWidget {
  const MyApp({super.key, this.databaseStartupError});

  final String? databaseStartupError;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'My Study Planner',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      ),
      home: MyHomePage(
        title: 'My Study Planner',
        databaseStartupError: databaseStartupError,
      ),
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
  const MyHomePage({super.key, required this.title, this.databaseStartupError});

  final String title;
  final String? databaseStartupError;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  // LOGIC: Goal maps include the database id and a boolean completion state.
  final List<Map<String, dynamic>> _goals = [];
  bool _isLoading = true;
  String? _loadError;

  @override
  void initState() {
    super.initState();
    if (widget.databaseStartupError == null) {
      _loadGoals();
    } else {
      _loadError = widget.databaseStartupError;
      _isLoading = false;
    }
  }

  // LOGIC: Read stored rows and convert SQLite's integer done flag to a bool.
  Future<void> _loadGoals() async {
    try {
      final savedGoals = await DatabaseHelper.instance.getGoals();
      if (!mounted) {
        return;
      }

      setState(() {
        _goals
          ..clear()
          ..addAll(
            savedGoals.map(
              (goal) => {
                'id': goal['id'] as int,
                'subject': goal['subject'] as String,
                'hours': goal['hours'] as int,
                'done': goal['done'] == 1,
              },
            ),
          );
        _isLoading = false;
      });
    } catch (error) {
      if (!mounted) {
        return;
      }

      setState(() {
        _loadError = error.toString();
        _isLoading = false;
      });
    }
  }

  void _showDatabaseError(String action, Object error) {
    if (!mounted) {
      return;
    }

    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text('Could not $action: $error')));
  }

  // LOGIC: Save the form result first, then show its generated id in the list.
  Future<void> _openAddGoalScreen() async {
    final result = await Navigator.push<Map<String, dynamic>>(
      context,
      MaterialPageRoute(builder: (context) => const AddGoalScreen()),
    );
    if (result == null || !mounted) {
      return;
    }

    final goalValues = <String, Object?>{
      'subject': result['subject'] as String,
      'hours': result['hours'] as int,
      'done': 0,
    };

    try {
      final id = await DatabaseHelper.instance.insertGoal(goalValues);
      if (!mounted) {
        return;
      }

      setState(() {
        _goals.add({
          'id': id,
          'subject': goalValues['subject'],
          'hours': goalValues['hours'],
          'done': false,
        });
      });
    } catch (error) {
      _showDatabaseError('save the goal', error);
    }
  }

  // LOGIC: Persist the changed completion flag before updating the display.
  Future<void> _toggleGoalCompletion(int index) async {
    final goal = _goals[index];
    final id = goal['id'] as int;
    final isDone = goal['done'] as bool;

    try {
      final updatedRows = await DatabaseHelper.instance.updateGoal(id, {
        'done': isDone ? 0 : 1,
      });
      if (updatedRows != 1) {
        throw StateError('Saved goal $id was not found for updating.');
      }
      if (!mounted) {
        return;
      }

      setState(() {
        goal['done'] = !isDone;
      });
    } catch (error) {
      _showDatabaseError('update the goal', error);
    }
  }

  // LOGIC: Delete the stored row before removing the goal from the display.
  Future<void> _deleteGoal(int index) async {
    final goal = _goals[index];
    final id = goal['id'] as int;

    try {
      final deletedRows = await DatabaseHelper.instance.deleteGoal(id);
      if (deletedRows != 1) {
        throw StateError('Saved goal $id was not found for deleting.');
      }
      if (!mounted) {
        return;
      }

      setState(() {
        _goals.removeWhere((item) => item['id'] == id);
      });
    } catch (error) {
      _showDatabaseError('delete the goal', error);
    }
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

      // STATIC: Show loading or database errors instead of incomplete goal data.
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _loadError != null
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Text('Could not load saved goals: $_loadError'),
              ),
            )
          : Column(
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
                // LOGIC: Summary values recalculate whenever the goal data changes.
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
                // LOGIC: Show an empty message or build a card for every saved goal.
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
      floatingActionButton: _isLoading || _loadError != null
          ? null
          : FloatingActionButton(
              onPressed: _openAddGoalScreen,
              tooltip: 'Add goal',
              child: const Icon(Icons.add),
            ),
    );
  }
}
