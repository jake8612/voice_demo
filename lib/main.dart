import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:speech_to_text/speech_to_text.dart';

void main() {
  runApp(const MainApp());
}

class MainApp extends StatefulWidget {
  const MainApp({super.key});

  @override
  State<MainApp> createState() => _MainAppState();
}

class _MainAppState extends State<MainApp> {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '音声再生デモ',
      home: MainPage(),
    );
  }
}

class MainPage extends StatefulWidget {
  const MainPage({super.key});

  @override
  State<MainPage> createState() => _MainPageState();
}

class _MainPageState extends State<MainPage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(toolbarHeight: 0),
      body: Center(
        child: Text('音再再生デモ'),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.of(context).push(
          MaterialPageRoute(
            builder: (context) => PlayPage(),
            fullscreenDialog: true,
          ),
        ),
        child: Icon(Icons.play_arrow_rounded),
      ),
    );
  }
}

class PlayPage extends StatefulWidget {
  const PlayPage({super.key});

  @override
  State<PlayPage> createState() => _PlayPageState();
}

class _PlayPageState extends State<PlayPage> {
  final _stt = SpeechToText();
  var _isRecording = false;
  var _result = '';
  @override
  void initState() {
    super.initState();
    _stt.initialize();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 0,
      ),
      body: Center(
        child: _isRecording
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text('認識中...$_result'),
                  TextButton(
                    onPressed: _stop,
                    child: Text('終了'),
                  ),
                ],
              )
            : Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Visibility(
                    visible: _result.isNotEmpty,
                    child: Text(_result),
                  ),
                  FilledButton(
                    onPressed: _startRecognize,
                    child: Text('音声認識開始'),
                  ),
                ],
              ),
      ),
    );
  }

  Future<void> _startRecognize() async {
    setState(() {
      _isRecording = true;
    });
    await _stt.listen(
      onResult: (result) async {
        _result = '';
        setState(() {
          _result += result.recognizedWords;
        });
        if (result.finalResult) {
          await _stop();
          return;
        }
      },
    );
  }

  Future<void> _stop() async {
    await _stt.stop();
    setState(() {
      _isRecording = false;
    });

    // 音声合成
    final tts = FlutterTts();
    final List<Object?> voices = await tts.getVoices;
    final jpVoices = <Map<String, String>>[];
    for (final voice in voices) {
      if (voice is! Map) continue;
      final locale = voice['locale']?.toString() ?? '';
      final networkRequired = int.tryParse(voice['network_required']?.toString() ?? '1') ?? 1;
      if (networkRequired == 1) continue;
      if (locale != 'ja-JP') continue;
      jpVoices.add(Map.from(voice));
    }
    for (final voice in jpVoices) {
      print(voice);
      await tts.setVoice(voice);
      await tts.speak(_result);
      await Future.delayed(Duration(seconds: 3));
    }
  }

  // ja-jp-x-jad-localが一番自然な男性の声
}
