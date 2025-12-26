// lib/text_space_screen.dart
import 'package:flutter/material.dart';
import 'dart:ui';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'package:permission_handler/permission_handler.dart';
import 'package:provider/provider.dart';
import 'app_colors.dart';
import 'questionnaire_welcome_screen.dart';
import 'app_data_provider.dart';

class TextSpaceScreen extends StatefulWidget {
  const TextSpaceScreen({Key? key}) : super(key: key);

  @override
  State<TextSpaceScreen> createState() => _TextSpaceScreenState();
}

class _TextSpaceScreenState extends State<TextSpaceScreen> {
  late TextEditingController _textController;
  late stt.SpeechToText _speech;
  bool _isListening = false;
  String _lastRecognizedWords = '';

  @override
  void initState() {
    super.initState();
    _speech = stt.SpeechToText();
    final savedText = context.read<AppData>().textInput;
    _textController = TextEditingController(text: savedText);
  }

  void _listen() async {
    var status = await Permission.microphone.request();
    if (status != PermissionStatus.granted) return;

    if (!_isListening) {
      bool available = await _speech.initialize();
      if (available) {
        setState(() => _isListening = true);
        _lastRecognizedWords = '';
        _speech.listen(
          onResult: (val) {
            setState(() {
              _textController.text =
                  _textController.text.replaceFirst(_lastRecognizedWords, '');
              _lastRecognizedWords = val.recognizedWords;
              _textController.text +=
                  (_textController.text.isEmpty ? '' : ' ') +
                      _lastRecognizedWords;
              context.read<AppData>().setText(_textController.text);
            });
          },
        );
      }
    } else {
      setState(() => _isListening = false);
      _speech.stop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final hasText = context.watch<AppData>().hasText;
    final Size screenSize = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Text Space',
            style: TextStyle(color: Colors.white70, fontFamily: 'Beiruti')),
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Stack(
        children: [
          _buildDecorativeCircles(screenSize),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                children: [
                  const SizedBox(height: 20),
                  const Text('مساحتك الآمنة',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                          fontFamily: 'Beiruti',
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                          color: AppColors.primaryText)),
                  const SizedBox(height: 40),

                  // النص على اليمين
                  Align(
                    alignment: Alignment.centerRight,
                    child: const Text(
                      'بماذا تشعر الآن؟',
                      style: TextStyle(
                          fontFamily: 'Beiruti',
                          fontSize: 18,
                          color: AppColors.primaryText),
                    ),
                  ),
                  const SizedBox(height: 10),

                  Expanded(child: _buildTextField()),
                  const SizedBox(height: 20),

                  // زر التالي بحجم ثابت
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: hasText
                          ? () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                    builder: (_) =>
                                        const QuestionnaireWelcomeScreen()),
                              );
                            }
                          : null,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: hasText
                            ? AppColors.buttonBackground
                            : Colors.grey.shade600,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(30)),
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        minimumSize:
                            const Size.fromHeight(50), // نفس حجم الأزرار الأخرى
                      ),
                      child: const Text('التالي',
                          style: TextStyle(
                              fontFamily: 'Beiruti',
                              fontSize: 18,
                              fontWeight: FontWeight.bold)),
                    ),
                  ),
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTextField() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Stack(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 50),
            child: TextField(
              controller: _textController,
              maxLines: null,
              textAlign: TextAlign.right,
              onChanged: (value) {
                context.read<AppData>().setText(value);
              },
              decoration: const InputDecoration(
                hintText: 'اكتب هنا...',
                border: InputBorder.none,
              ),
            ),
          ),
          Positioned(
            left: 10,
            bottom: 10,
            child: IconButton(
              icon: Icon(_isListening ? Icons.mic : Icons.mic_none,
                  color: AppColors.buttonBackground),
              onPressed: _listen,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDecorativeCircles(Size size) {
    return Stack(
      children: [
        Positioned(
          top: -size.width * 0.3,
          right: -size.width * 0.4,
          child: Container(
            width: size.width * 0.9,
            height: size.width * 0.9,
            decoration: const BoxDecoration(
              color: AppColors.decorativeCircle,
              shape: BoxShape.circle,
            ),
          ),
        ),
        BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 80, sigmaY: 80),
          child: Container(color: Colors.transparent),
        ),
      ],
    );
  }
}
