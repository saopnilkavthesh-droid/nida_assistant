import 'package:flutter/material.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:audioplayers/audioplayers.dart';

void main() {
  runApp(const NidaApp());
}

class NidaApp extends StatelessWidget {
  const NidaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Nida Assistant',
      theme: ThemeData.dark(),
      home: const VoiceAssistant(),
    );
  }
}

class VoiceAssistant extends StatefulWidget {
  const VoiceAssistant({super.key});

  @override
  State<VoiceAssistant> createState() => _VoiceAssistantState();
}

class _VoiceAssistantState extends State<VoiceAssistant> {
  late stt.SpeechToText _speech;
  bool _isListening = false;
  String _text = "Assalamualaikum Sir, Main Nida hoon — boliye kya madad chahiye?";
  final AudioPlayer _player = AudioPlayer();

  @override
  void initState() {
    super.initState();
    _speech = stt.SpeechToText();
  }

  Future<void> _listen() async {
    if (!_isListening) {
      bool available = await _speech.initialize();
      if (available) {
        setState(() => _isListening = true);
        _speech.listen(onResult: (result) {
          setState(() => _text = result.recognizedWords);
          if (result.finalResult) {
            _sendToServer(_text);
          }
        });
      }
    } else {
      setState(() => _isListening = false);
      _speech.stop();
    }
  }

  Future<void> _sendToServer(String command) async {
    final url = Uri.parse("https://your-server.example.com/nida-voice"); // 🔗 अपना सर्वर लिंक यहाँ डालना होगा
    final response = await http.post(url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'text': command}));

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      String reply = data['reply'] ?? "Kuch samajh nahi aaya, Sir!";
      String audioUrl = data['audioUrl'] ?? "";

      setState(() {
        _text = "Nida: $reply";
      });

      if (audioUrl.isNotEmpty) {
        await _player.play(UrlSource(audioUrl));
      }
    } else {
      setState(() {
        _text = "Server se connection nahi ho paya.";
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: const Text('🪄 Nida Assistant'),
        backgroundColor: Colors.deepPurple,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              _text,
              style: const TextStyle(fontSize: 18, color: Colors.white),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 30),
            FloatingActionButton(
              backgroundColor: Colors.purpleAccent,
              onPressed: _listen,
              child: Icon(_isListening ? Icons.mic : Icons.mic_none, size: 32),
            ),
          ],
        ),
      ),
    );
  }
}
