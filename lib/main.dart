import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'dart:async';
import 'package:wakelock_plus/wakelock_plus.dart';

void main() {
  runApp(const WorkoutApp());
}

class WorkoutApp extends StatelessWidget {
  const WorkoutApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'برنامجي الرياضي',
      debugShowCheckedModeBanner: false,
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [Locale('ar', 'AE')],
      locale: const Locale('ar', 'AE'),
      theme: ThemeData(
        brightness: Brightness.dark,
        primarySwatch: Colors.teal,
        scaffoldBackgroundColor: const Color(0xFF121212),
        useMaterial3: true,
      ),
      home: const HomeScreen(),
    );
  }
}

class Exercise {
  final String name;
  final String muscleGroup;
  final String description;
  final int sets;
  final int durationSeconds;
  final int restSeconds;

  Exercise({
    required this.name,
    required this.muscleGroup,
    required this.description,
    required this.sets,
    required this.durationSeconds,
    required this.restSeconds,
  });
}

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final List<Exercise> sundayExercises = [
      Exercise(
        name: 'تمرين البلانك (Plank)',
        muscleGroup: 'البطن',
        description: 'ثبّت جسمك بخط مستقيم على الساعدين وأصابع القدمين مع شد عضلات البطن.',
        sets: 3,
        durationSeconds: 30,
        restSeconds: 15,
      ),
      Exercise(
        name: 'تمرين رفع الأرجل',
        muscleGroup: 'البطن',
        description: 'استلقِ على ظهرك وارفع رجليك ببطء للأعلى ثم أنزلهما دون ملامسة الأرض.',
        sets: 3,
        durationSeconds: 40,
        restSeconds: 20,
      ),
      Exercise(
        name: 'تمرين سوبرمان (Superman)',
        muscleGroup: 'الظهر',
        description: 'استلقِ على بطنك وارفع ذراعيك وساقيك معاً لبضع ثوانٍ ثم انزل ببطء.',
        sets: 3,
        durationSeconds: 30,
        restSeconds: 20,
      ),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('البرنامج الرياضي الأسبوعي'),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Card(
              color: const Color(0xFF1E1E1E),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              child: ListTile(
                contentPadding: const EdgeInsets.all(16),
                leading: const CircleAvatar(
                  backgroundColor: Colors.teal,
                  child: Icon(Icons.fitness_center, color: Colors.white),
                ),
                title: const Text(
                  'يوم الأحد: البطن والظهر',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                subtitle: Text('${sundayExercises.length} تمارين • يعمل بدون إنترنت'),
                trailing: const Icon(Icons.arrow_forward_ios),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => WorkoutPlayerScreen(
                        dayTitle: 'الأحد: البطن والظهر',
                        exercises: sundayExercises,
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class WorkoutPlayerScreen extends StatefulWidget {
  final String dayTitle;
  final List<Exercise> exercises;

  const WorkoutPlayerScreen({
    super.key,
    required this.dayTitle,
    required this.exercises,
  });

  @override
  State<WorkoutPlayerScreen> createState() => _WorkoutPlayerScreenState();
}

class _WorkoutPlayerScreenState extends State<WorkoutPlayerScreen> {
  int currentIndex = 0;
  int currentSet = 1;
  bool isResting = false;
  bool isRunning = false;
  late int remainingSeconds;
  Timer? timer;

  @override
  void initState() {
    super.initState();
    WakelockPlus.enable();
    remainingSeconds = widget.exercises[0].durationSeconds;
  }

  @override
  void dispose() {
    timer?.cancel();
    WakelockPlus.disable();
    super.dispose();
  }

  void startTimer() {
    setState(() => isRunning = true);
    timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (remainingSeconds > 0) {
        setState(() => remainingSeconds--);
      } else {
        t.cancel();
        handlePhaseComplete();
      }
    });
  }

  void pauseTimer() {
    timer?.cancel();
    setState(() => isRunning = false);
  }

  void handlePhaseComplete() {
    final currentEx = widget.exercises[currentIndex];
    if (!isResting) {
      if (currentSet < currentEx.sets) {
        setState(() {
          isResting = true;
          remainingSeconds = currentEx.restSeconds;
        });
        startTimer();
      } else {
        nextExercise();
      }
    } else {
      setState(() {
        isResting = false;
        currentSet++;
        remainingSeconds = currentEx.durationSeconds;
      });
      startTimer();
    }
  }

  void nextExercise() {
    timer?.cancel();
    if (currentIndex < widget.exercises.length - 1) {
      setState(() {
        currentIndex++;
        currentSet = 1;
        isResting = false;
        isRunning = false;
        remainingSeconds = widget.exercises[currentIndex].durationSeconds;
      });
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('أحسنت! أنهيت تمارين اليوم بالكامل 🎉')),
      );
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final ex = widget.exercises[currentIndex];
    final themeColor = isResting ? Colors.orangeAccent : Colors.tealAccent;

    return Scaffold(
      appBar: AppBar(title: Text(widget.dayTitle)),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              children: [
                Text(
                  isResting ? 'وقت الراحة' : 'تمرين: ${ex.muscleGroup}',
                  style: TextStyle(fontSize: 20, color: themeColor, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Text(
                  ex.name,
                  style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text(
                  'الجولة $currentSet من ${ex.sets}',
                  style: const TextStyle(fontSize: 18, color: Colors.grey),
                ),
                const SizedBox(height: 16),
                Text(
                  ex.description,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 16, height: 1.5),
                ),
              ],
            ),
            Stack(
              alignment: Alignment.center,
              children: [
                SizedBox(
                  width: 200,
                  height: 200,
                  child: CircularProgressIndicator(
                    value: isResting
                        ? remainingSeconds / ex.restSeconds
                        : remainingSeconds / ex.durationSeconds,
                    strokeWidth: 12,
                    color: themeColor,
                    backgroundColor: Colors.grey.shade800,
                  ),
                ),
                Text(
                  '$remainingSeconds',
                  style: const TextStyle(fontSize: 64, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                ElevatedButton.icon(
                  onPressed: isRunning ? pauseTimer : startTimer,
                  icon: Icon(isRunning ? Icons.pause : Icons.play_arrow),
                  label: Text(isRunning ? 'إيقاف مؤقت' : 'ابدأ الآن'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: themeColor,
                    foregroundColor: Colors.black,
                    padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
                  ),
                ),
                OutlinedButton.icon(
                  onPressed: nextExercise,
                  icon: const Icon(Icons.skip_next),
                  label: const Text('التالي'),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
