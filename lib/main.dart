import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:permission_handler/permission_handler.dart';

void main() {
  runApp(const AssistantApp());
}

class AssistantApp extends StatelessWidget {
  const AssistantApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Assistant App',
      debugShowCheckedModeBanner: false,
      localizationsDelegates: const [
        // Add localization delegates if expanding
      ],
      home: const AssistantHome(),
    );
  }
}

class AssistantHome extends StatefulWidget {
  const AssistantHome({super.key});

  @override
  State<AssistantHome> createState() => _AssistantHomeState();
}

class _AssistantHomeState extends State<AssistantHome>
    with SingleTickerProviderStateMixin {
  static const platform = MethodChannel('com.assistant_app/native');

  late Timer _clockTimer;
  String _timeString = '';
  bool _listening = false;
  bool _isPolish = true;

  late AnimationController _animController;

  @override
  void initState() {
    super.initState();
    _updateTime();
    _clockTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      _updateTime();
    });

    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat();
  }

  @override
  void dispose() {
    _clockTimer.cancel();
    _animController.dispose();
    super.dispose();
  }

  void _updateTime() {
    final now = DateTime.now();
    setState(() {
      _timeString = '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';
    });
  }

  Future<void> _toggleListening() async {
    try {
        if (!_listening) {
        var status = await Permission.microphone.status;
        if (!status.isGranted) {
          status = await Permission.microphone.request();
        }
        if (!status.isGranted) {
          if (!mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: Text(_isPolish ? 'Brak uprawnień do mikrofonu' : 'Microphone permission denied'),
          ));
          return;
        }

        setState(() => _listening = true);
        await platform.invokeMethod('startListening', {'lang': _isPolish ? 'pl' : 'en'});
      } else {
        setState(() => _listening = false);
        await platform.invokeMethod('stopListening');
        await platform.invokeMethod('speak', {
          'text': _isPolish ? 'Słucham' : 'I am listening',
          'lang': _isPolish ? 'pl' : 'en'
        });
      }
    } on PlatformException catch (e) {
      debugPrint('Platform error: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Stack(
        children: [
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFF1E3C72), Color(0xFF2A5298)],
              ),
            ),
          ),
          // soft glow overlay to mimic edge lighting
          Positioned.fill(
            child: IgnorePointer(
              child: Container(
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    center: Alignment(-0.5, -0.7),
                    radius: 1.2,
                    colors: [Colors.white.withOpacity(0.06), Colors.transparent],
                  ),
                ),
              ),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const SizedBox(width: 48),
                      Text(
                        _timeString,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 56,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Row(
                        children: [
                          IconButton(
                            onPressed: () {
                              setState(() => _isPolish = !_isPolish);
                            },
                            icon: const Icon(Icons.language, color: Colors.white),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Expanded(
                    child: Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: size.width * 0.78,
                            height: size.height * 0.45,
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.04),
                              borderRadius: BorderRadius.circular(28),
                              border: Border.all(color: Colors.white24),
                            ),
                            child: Stack(
                              children: [
                                // subtle inner gradient
                                Positioned.fill(
                                  child: Container(
                                    decoration: BoxDecoration(
                                      gradient: LinearGradient(
                                        colors: [Colors.white10, Colors.transparent],
                                        begin: Alignment.topCenter,
                                        end: Alignment.bottomCenter,
                                      ),
                                      borderRadius: BorderRadius.circular(28),
                                    ),
                                  ),
                                ),
                                const Center(
                                  child: Icon(Icons.mic, color: Colors.white24, size: 96),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 28),
                          // waveform
                          SizedBox(
                            height: 80,
                            width: size.width * 0.9,
                            child: AnimatedBuilder(
                              animation: _animController,
                              builder: (context, child) {
                                return CustomPaint(
                                  painter: WavePainter(_animController.value, _listening),
                                );
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  // microphone button
                  Padding(
                    padding: const EdgeInsets.only(bottom: 24.0),
                    child: Center(
                      child: GestureDetector(
                        onTap: _toggleListening,
                        child: Container(
                          width: 86,
                          height: 86,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: LinearGradient(
                              colors: _listening
                                  ? [Colors.pinkAccent, Colors.deepPurpleAccent]
                                  : [Colors.white, Colors.white24],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.35),
                                blurRadius: 12,
                                offset: const Offset(0, 6),
                              ),
                            ],
                          ),
                          child: Icon(
                            _listening ? Icons.mic : Icons.mic_none,
                            color: _listening ? Colors.white : Colors.black87,
                            size: 40,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class WavePainter extends CustomPainter {
  final double progress;
  final bool active;

  WavePainter(this.progress, this.active);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..shader = LinearGradient(
        colors: active
            ? [Colors.pinkAccent, Colors.deepPurpleAccent]
            : [Colors.white54, Colors.white24],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));

    final path = Path();
    final rng = Random((progress * 1000).toInt());
    final midY = size.height / 2;
    final amplitude = active ? size.height * 0.35 : size.height * 0.12;

    for (double x = 0; x <= size.width; x++) {
      final norm = x / size.width;
      final y = midY + sin((norm * 2 * pi) + (progress * 2 * pi)) * amplitude * (0.6 + rng.nextDouble() * 0.8);
      if (x == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant WavePainter oldDelegate) => true;
}
