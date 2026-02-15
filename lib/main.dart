import 'dart:async';

import 'package:flutter/material.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'package:flutter_tts/flutter_tts.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Mini aplicacion de STT + TTS',
      theme: ThemeData(primarySwatch: Colors.blue),
      home: const HomePage(),
      debugShowCheckedModeBanner: false,
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  // Speech + TTS
  late stt.SpeechToText _speech;
  final FlutterTts _flutterTts = FlutterTts();

  // Estado UI
  bool _isListening = false;
  String _recognizedText = 'Aquí aparecerá el texto reconocido por voz.';
  final TextEditingController _textController = TextEditingController();

  // Acciones visuales
  Color _backgroundColor = Colors.white;
  Color _textColor = Colors.black;
  String _currentMode = "NORMAL";

  // Modo arcoíris
  Timer? _rainbowTimer;
  int _rainbowIndex = 0;
  final List<Color> _rainbowColors = [
    Colors.red,
    Colors.orange,
    Colors.yellow,
    Colors.green,
    Colors.blue,
    Colors.purple,
  ];

  @override
  void initState() {
    super.initState();
    _speech = stt.SpeechToText();
    _initTts();
  }

  Future<void> _initTts() async {
    await _flutterTts.setLanguage("es-ES");
    await _flutterTts.setSpeechRate(0.5);
    await _flutterTts.setPitch(1.0);
  }

  void _stopRainbowMode() {
    _rainbowTimer?.cancel();
    _rainbowTimer = null;
  }

  void _startRainbowMode() {
    _stopRainbowMode();
    _rainbowIndex = 0;

    _rainbowTimer = Timer.periodic(const Duration(milliseconds: 450), (_) {
      setState(() {
        _backgroundColor = _rainbowColors[_rainbowIndex];
        _textColor = Colors.white;
        _rainbowIndex = (_rainbowIndex + 1) % _rainbowColors.length;
      });
    });
  }

  Future<void> _processCommand(String texto) async {
    final text = texto.toLowerCase().trim();

    // REINICIAR
    if (text.contains("reiniciar")) {
      _stopRainbowMode();
      setState(() {
        _backgroundColor = Colors.white;
        _textColor = Colors.black;
        _currentMode = "NORMAL";
        _recognizedText = "Reiniciado";
        _textController.clear();
      });
      await _flutterTts.speak("Reiniciado");
      return;
    }

    // ARCOIRIS
    if (text.contains("arcoiris") || text.contains("arcoíris")) {
      setState(() {
        _currentMode = "ARCOIRIS";
      });
      _startRainbowMode();
      await _flutterTts.speak("Modo arcoiris activado");
      return;
    }

    // Cualquier modo fijo cancela arcoíris
    if (text.contains("oscuro")) {
      _stopRainbowMode();
      setState(() {
        _backgroundColor = Colors.black;
        _textColor = Colors.white;
        _currentMode = "OSCURO";
      });
      await _flutterTts.speak("Modo oscuro activado");
      return;
    }

    if (text.contains("rojo")) {
      _stopRainbowMode();
      setState(() {
        _backgroundColor = Colors.red;
        _textColor = Colors.white;
        _currentMode = "ROJO";
      });
      await _flutterTts.speak("Color rojo activado");
      return;
    }

    if (text.contains("verde")) {
      _stopRainbowMode();
      setState(() {
        _backgroundColor = Colors.green;
        _textColor = Colors.black;
        _currentMode = "VERDE";
      });
      await _flutterTts.speak("Color verde activado");
      return;
    }

    if (text.contains("azul")) {
      _stopRainbowMode();
      setState(() {
        _backgroundColor = Colors.blue;
        _textColor = Colors.white;
        _currentMode = "AZUL";
      });
      await _flutterTts.speak("Color azul activado");
      return;
    }
  }

  Future<void> _listen() async {
    if (!_isListening) {
      final available = await _speech.initialize(
        onStatus: (val) => print('onStatus: $val'),
        onError: (val) => print('onError: $val'),
      );

      if (available) {
        setState(() {
          _isListening = true;
          _recognizedText = 'Escuchando...';
        });

        _speech.listen(
          localeId: 'es_ES',
          onResult: (val) async {
            setState(() {
              _recognizedText = val.recognizedWords;
              _textController.text = _recognizedText;
            });

            if (val.finalResult) {
              await _processCommand(_recognizedText);
              setState(() {
                _isListening = false;
              });
              _speech.stop();
            }
          },
        );
      } else {
        setState(() {
          _recognizedText = 'El reconocimiento de voz no está disponible.';
        });
      }
    } else {
      setState(() {
        _isListening = false;
      });
      _speech.stop();
    }
  }

  Future<void> _speak() async {
    // Si está escuchando, paramos para que no “se pisen”
    if (_isListening) {
      setState(() => _isListening = false);
      _speech.stop();
    }

    String text = _textController.text.trim();
    if (text.isEmpty) text = _recognizedText;

    if (text.isNotEmpty) {
      await _flutterTts.stop();
      await _flutterTts.speak(text);
    }
  }

  @override
  void dispose() {
    _stopRainbowMode();
    _speech.stop();
    _flutterTts.stop();
    _textController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Speech to Text & TTS Demo')),
      body: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        color: _backgroundColor,
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // “Pill” de modo actual
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.25),
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(color: Colors.white.withOpacity(0.3)),
                ),
                child: Text(
                  "Modo actual: $_currentMode",
                  style: TextStyle(
                    color: _textColor,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ),

              const SizedBox(height: 16),

              Text(
                'Texto reconocido por voz:',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: _textColor,
                ),
              ),
              const SizedBox(height: 8),

              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey),
                  borderRadius: BorderRadius.circular(8),
                  color: Colors.white.withOpacity(0.15),
                ),
                height: 80,
                child: SingleChildScrollView(
                  child: Text(
                    _recognizedText,
                    style: TextStyle(fontSize: 16, color: _textColor),
                  ),
                ),
              ),

              const SizedBox(height: 16),

              ElevatedButton.icon(
                onPressed: _listen,
                icon: Icon(_isListening ? Icons.mic_off : Icons.mic),
                label: Text(_isListening ? 'Detener escucha' : 'Escuchar'),
              ),

              const SizedBox(height: 24),

              const Text(
                'Texto para leer en voz alta:',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),

              TextField(
                controller: _textController,
                maxLines: 3,
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                  hintText:
                      'Escribe aquí el texto que quieres que la app lea...',
                ),
              ),

              const SizedBox(height: 16),

              ElevatedButton.icon(
                onPressed: _speak,
                icon: const Icon(Icons.volume_up),
                label: const Text('Leer en voz alta'),
              ),

              const SizedBox(height: 16),

              Text(
                'Comandos: rojo, verde, azul, oscuro, arcoiris, reiniciar',
                style: TextStyle(color: _textColor),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
