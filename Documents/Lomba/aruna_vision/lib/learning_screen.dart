import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:video_player/video_player.dart';

import 'models/history_entry.dart';
import 'routes.dart';

class LearningScreen extends StatefulWidget {
  final String studentName;
  final String topic;

  const LearningScreen({super.key, required this.studentName, required this.topic});

  @override
  State<LearningScreen> createState() => _LearningScreenState();
}

class _LearningScreenState extends State<LearningScreen> {
  late VideoPlayerController _controller;
  bool _videoReady = false;
  bool _quizAnswered = false;
  bool _savedHistory = false;
  String? _selectedAnswer;
  String _feedbackText = '';

  final _question = 'Which color does Aruna the friendly fish like?';
  final _options = ['Blue', 'Yellow', 'Red'];
  final _correctAnswer = 'Blue';

  @override
  void initState() {
    super.initState();
    _controller = VideoPlayerController.networkUrl(
      Uri.parse('https://flutter.github.io/assets-for-api-docs/assets/videos/butterfly.mp4'),
    )
      ..initialize().then((_) {
        setState(() {
          _videoReady = true;
          _controller.play();
        });
      })
      ..addListener(_videoListener);
  }

  void _videoListener() {
    if (!_controller.value.isInitialized) {
      return;
    }

    final isFinished = _controller.value.position >= _controller.value.duration;
    if (isFinished && _controller.value.isPlaying) {
      _controller.pause();
    }
  }

  Future<void> _saveSession(int score) async {
    if (_savedHistory) return;
    _savedHistory = true;

    final prefs = await SharedPreferences.getInstance();
    final existingList = prefs.getStringList('history_entries') ?? [];
    final entry = HistoryEntry(
      studentName: widget.studentName,
      topic: widget.topic,
      score: score,
      date: DateTime.now().toIso8601String(),
    );
    existingList.add(jsonEncode(entry.toJson()));
    await prefs.setStringList('history_entries', existingList);
  }

  void _selectAnswer(String answer) {
    if (_quizAnswered) return;
    setState(() {
      _selectedAnswer = answer;
      _quizAnswered = true;
      if (answer == _correctAnswer) {
        _feedbackText = 'Correct! Great job, ${widget.studentName}.';
      } else {
        _feedbackText = 'Try again next time. The right choice was $_correctAnswer.';
      }
    });
    final score = answer == _correctAnswer ? 100 : 0;
    _saveSession(score);
  }

  @override
  void dispose() {
    _controller.removeListener(_videoListener);
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Learning Session'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Topic: ${widget.topic}',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 16),
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Column(
                  children: [
                    AspectRatio(
                      aspectRatio: _videoReady ? _controller.value.aspectRatio : 16 / 9,
                      child: _videoReady
                          ? VideoPlayer(_controller)
                          : const Center(
                              child: CircularProgressIndicator(color: Colors.teal),
                            ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const Text(
                            'Aruna explains this topic with a fun animation! Watch the video, then answer the question below.',
                            style: TextStyle(fontSize: 16),
                          ),
                          const SizedBox(height: 12),
                          ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.teal,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                            icon: const Icon(Icons.play_arrow),
                            label: const Text('Play / Pause'),
                            onPressed: () {
                              if (!_videoReady) return;
                              setState(() {
                                if (_controller.value.isPlaying) {
                                  _controller.pause();
                                } else {
                                  _controller.play();
                                }
                              });
                            },
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'Quiz Time',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      _question,
                      style: const TextStyle(fontSize: 18),
                    ),
                    const SizedBox(height: 16),
                    ..._options.map((option) {
                      final selected = option == _selectedAnswer;
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: selected ? Colors.orange : Colors.cyan,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                            padding: const EdgeInsets.symmetric(vertical: 16),
                          ),
                          onPressed: () => _selectAnswer(option),
                          child: Text(option, style: const TextStyle(fontSize: 16)),
                        ),
                      );
                    }),
                    if (_quizAnswered) ...[
                      const SizedBox(height: 16),
                      Text(
                        _feedbackText,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: _selectedAnswer == _correctAnswer ? Colors.green[700] : Colors.red[700],
                        ),
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.amber,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 16),
                        ),
                        onPressed: () {
                          Navigator.pushNamedAndRemoveUntil(
                            context,
                            ArunaVisionRoutes.home,
                            (route) => false,
                          );
                        },
                        child: const Text('Return to Home', style: TextStyle(fontSize: 16)),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
