import 'package:flutter/material.dart';
import 'package:testflutter/db_helper.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Mes Tâches',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.indigo,
          brightness: Brightness.light,
        ),
        scaffoldBackgroundColor: const Color(0xFFF5F7FA),
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.transparent,
          elevation: 0,
          centerTitle: true,
          titleTextStyle: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        cardTheme: const CardThemeData(
          elevation: 8,
          shadowColor: Color(
            0x26008A,
          ), // équivalent à Colors.indigo.withOpacity(0.15)
          surfaceTintColor:
              Colors.transparent, // Optionnel : évite l'effet tint Material 3
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(20)),
          ),
          clipBehavior: Clip.antiAlias,
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,
          hintStyle: TextStyle(color: Colors.grey.shade500),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 20,
            vertical: 16,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide.none,
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: const BorderSide(color: Colors.indigo, width: 2),
          ),
        ),
        floatingActionButtonTheme: const FloatingActionButtonThemeData(
          backgroundColor: Colors.indigo,
          elevation: 8,
        ),
      ),
      home: const MyHomePage(),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key});

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> with TickerProviderStateMixin {
  List<Map<String, dynamic>> _todos = [];
  final _controller = TextEditingController();
  final _focusNode = FocusNode();

  Future<void> _addTask() async {
    if (_controller.text.isNotEmpty) {
      await DbHelper.insertTask(_controller.text);
      _controller.clear();
      _fetchTasks();
      _focusNode.unfocus();
    }
  }

  Future<void> _fetchTasks() async {
    final tasks = await DbHelper.getTasks();
    setState(() {
      _todos = tasks;
    });
  }

  Future<void> _updateTask(int id, int done) async {
    await DbHelper.updateTask(id, done == 0 ? 1 : 0);
    _fetchTasks();
  }

  Future<void> _deleteTask(int id) async {
    await DbHelper.deleteTask(id);
    _fetchTasks();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Tâche supprimée'),
        duration: Duration(seconds: 2),
      ),
    );
  }

  @override
  void initState() {
    super.initState();
    _fetchTasks();
  }

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text('Mes Tâches'),
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Colors.indigo, Colors.deepPurpleAccent],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.indigoAccent, Colors.white],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            stops: [0.0, 0.3],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 20),
                Text(
                  'Organisez votre journée avec style',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    color: Colors.white.withOpacity(0.9),
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 24),
                TextField(
                  controller: _controller,
                  focusNode: _focusNode,
                  decoration: const InputDecoration(
                    hintText: 'Nouvelle tâche...',
                    prefixIcon: Icon(Icons.edit_outlined),
                  ),
                  onSubmitted: (_) => _addTask(),
                ),
                const SizedBox(height: 24),
                Expanded(
                  child: _todos.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.task_alt_rounded,
                                size: 100,
                                color: Colors.indigo.withOpacity(0.6),
                              ),
                              const SizedBox(height: 24),
                              Text(
                                'Aucune tâche pour le moment',
                                style: Theme.of(context).textTheme.titleLarge
                                    ?.copyWith(color: Colors.grey.shade700),
                              ),
                              const SizedBox(height: 12),
                              Text(
                                'Ajoutez-en une pour commencer !',
                                style: TextStyle(
                                  color: Colors.grey.shade600,
                                  fontSize: 16,
                                ),
                              ),
                            ],
                          ),
                        )
                      : ListView.builder(
                          itemCount: _todos.length,
                          itemBuilder: (context, index) {
                            final todo = _todos[index];
                            final bool isCompleted = todo['done'] == 1;

                            return Padding(
                              padding: const EdgeInsets.only(bottom: 16),
                              child: Dismissible(
                                key: ValueKey(todo['id']),
                                direction: DismissDirection.endToStart,
                                background: Container(
                                  decoration: BoxDecoration(
                                    gradient: const LinearGradient(
                                      colors: [Colors.redAccent, Colors.red],
                                    ),
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  alignment: Alignment.centerRight,
                                  padding: const EdgeInsets.only(right: 32),
                                  child: const Icon(
                                    Icons.delete_forever,
                                    color: Colors.white,
                                    size: 32,
                                  ),
                                ),
                                onDismissed: (_) => _deleteTask(todo['id']),
                                child: ScaleTransition(
                                  scale: Tween<double>(begin: 0.95, end: 1.0)
                                      .animate(
                                        CurvedAnimation(
                                          parent: AnimationController(
                                            vsync: this,
                                            duration: const Duration(
                                              milliseconds: 400,
                                            ),
                                          )..forward(),
                                          curve: Curves.easeOutBack,
                                        ),
                                      ),
                                  child: Card(
                                    color: isCompleted
                                        ? Colors.grey.shade50.withOpacity(0.8)
                                        : Colors.white,
                                    child: Container(
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(20),
                                        gradient: isCompleted
                                            ? null
                                            : LinearGradient(
                                                colors: [
                                                  Colors.indigo.withOpacity(
                                                    0.05,
                                                  ),
                                                  Colors.white,
                                                ],
                                                begin: Alignment.topLeft,
                                                end: Alignment.bottomRight,
                                              ),
                                      ),
                                      child: ListTile(
                                        contentPadding:
                                            const EdgeInsets.symmetric(
                                              horizontal: 20,
                                              vertical: 12,
                                            ),
                                        leading: Transform.scale(
                                          scale: 1.2,
                                          child: Checkbox(
                                            value: isCompleted,
                                            activeColor: Colors.indigo,
                                            checkColor: Colors.white,
                                            shape: const CircleBorder(),
                                            side: BorderSide(
                                              color: Colors.indigo.withOpacity(
                                                0.6,
                                              ),
                                              width: 2,
                                            ),
                                            onChanged: (_) => _updateTask(
                                              todo['id'],
                                              todo['done'],
                                            ),
                                          ),
                                        ),
                                        title: Text(
                                          todo['task'],
                                          style: TextStyle(
                                            fontSize: 18,
                                            fontWeight: FontWeight.w600,
                                            decoration: isCompleted
                                                ? TextDecoration.lineThrough
                                                : TextDecoration.none,
                                            decorationThickness: 2.5,
                                            color: isCompleted
                                                ? Colors.grey.shade500
                                                : Colors.black87,
                                          ),
                                        ),
                                        trailing: isCompleted
                                            ? Icon(
                                                Icons.check_circle,
                                                color: Colors.green.shade600,
                                                size: 28,
                                              )
                                            : null,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _addTask(),
        child: const Icon(Icons.add, size: 30),
      ),
    );
  }
}
