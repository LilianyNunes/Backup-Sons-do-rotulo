import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:sons_do_rotulo_novo/pages/text_analyzer.dart';
import 'package:audioplayers/audioplayers.dart';
import 'dart:async';
import 'package:flutter/foundation.dart';

import 'package:sons_do_rotulo_novo/pages/setup_page.dart';
import 'package:sons_do_rotulo_novo/pages/about_page.dart';
import 'package:sons_do_rotulo_novo/pages/visual_feedback_page.dart';
import 'package:sons_do_rotulo_novo/pages/retorno_tatil_service.dart';
import 'package:sons_do_rotulo_novo/styles/app_colors.dart';

class ScanPage extends StatefulWidget {
  const ScanPage({super.key});

  @override
  State<ScanPage> createState() => _ScanPageState();
}

class _ScanPageState extends State<ScanPage> with WidgetsBindingObserver {
  CameraController? _controller;
  bool _hasPermission = false;
  bool _isProcessing = false;

  bool visual = true;
  bool vibracao = false;
  bool sonoro = false;

  final AudioPlayer _player = AudioPlayer();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _requestCameraPermission();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _controller?.dispose();
    _player.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _checkPermissionAfterSettings();
    }
  }

  Future<void> _checkPermissionAfterSettings() async {
    final status = await Permission.camera.status;
    if (status.isGranted && !_hasPermission) {
      setState(() => _hasPermission = true);
      _initializeCamera();
    }
  }

  Future<void> _requestCameraPermission() async {
    final status = await Permission.camera.status;

    if (status.isGranted) {
      setState(() => _hasPermission = true);
      _initializeCamera();
    } else {
      final result = await Permission.camera.request();

      if (result.isGranted) {
        setState(() => _hasPermission = true);
        _initializeCamera();
      } else if (result.isPermanentlyDenied) {
        await openAppSettings();
      } else {
        _showPermissionDialog();
      }
    }
  }

  void _showPermissionDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Permissão necessária'),
        content: const Text(
            'É necessário permitir o uso da câmera para escanear os rótulos. '
            'Você será redirecionado para as configurações do aplicativo.'),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              openAppSettings();
            },
            child: const Text('Entendi'),
          ),
        ],
      ),
    );
  }

  Future<void> _initializeCamera() async {
    final cameras = await availableCameras();
    if (cameras.isEmpty) {
      return;
    }
    final camera = cameras.first;

    _controller = CameraController(
      camera,
      ResolutionPreset.medium,
      enableAudio: false,
    );

    try {
      await _controller!.initialize();
      if (!mounted) return;
      setState(() {});

      Future.delayed(const Duration(seconds: 1), () {
        if (mounted) _startAutoScanLoop();
      });
    } catch (e) {
      if (kDebugMode) {
        print("Erro ao inicializar a câmera: $e");
      }
    }
  }

  void _startAutoScanLoop() {
    if (!_hasPermission ||
        _controller == null ||
        !_controller!.value.isInitialized) return;

    Timer.periodic(const Duration(seconds: 4), (timer) async {
      if (!mounted ||
          !_hasPermission ||
          _controller == null ||
          !_controller!.value.isInitialized) {
        timer.cancel();
        return;
      }

      if (!_isProcessing) {
        setState(() {
          _isProcessing = true;
        });
        await _scanImage();
        if (mounted) {
          setState(() {
            _isProcessing = false;
          });
        }
      }
    });
  }

  Future<void> _scanImage() async {
    if (_controller == null || !_controller!.value.isInitialized) return;

    try {
      final picture = await _controller!.takePicture();
      final inputImage = InputImage.fromFilePath(picture.path);
      final textRecognizer =
          TextRecognizer(script: TextRecognitionScript.latin);
      final recognizedText = await textRecognizer.processImage(inputImage);
      final recognized = recognizedText.text;
      await textRecognizer.close();
      
      final detectedWarnings = TextAnalyzer.checkFuzzyMatches(recognized);

      if (detectedWarnings.isNotEmpty) {
        for (String warning in detectedWarnings) {
          final feedbackTasks = <Future<void>>[];

          if (sonoro) {
            feedbackTasks.add(_playBips(warning));
          }

          if (vibracao) {
            if (warning.contains('AÇÚCAR')) {
              feedbackTasks.add(RetornoTatil.alertaAcucar());
            } else if (warning.contains('SÓDIO')) {
              feedbackTasks.add(RetornoTatil.alertaSodio());
            } else if (warning.contains('GORDURA')) {
              feedbackTasks.add(RetornoTatil.alertaGordura());
            }
          }

          final backgroundFeedback = Future.wait(feedbackTasks);

          if (visual) {
            await _showVisualAlert(warning);
          }

          await backgroundFeedback;
        }
      }
    } catch (e) {
      if (kDebugMode) {
        print('Erro ao escanear o texto: $e');
      }
    }
  }

  Future<void> _showVisualAlert(String warning) async {
    Color color = Colors.white;
    String alertText = 'Alerta Visual';

    if (warning.contains('AÇÚCAR')) {
      color = Colors.blue.shade800;
      alertText = 'ALTO EM AÇÚCAR ADICIONADO';
    } else if (warning.contains('SÓDIO')) {
      color = Colors.orange.shade800;
      alertText = 'ALTO EM SÓDIO';
    } else if (warning.contains('GORDURA')) {
      color = Colors.purple.shade800;
      alertText = 'ALTO EM GORDURA SATURADA';
    }

    if (!mounted) return;

    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => VisualFeedbackPage(
          feedbackColor: color,
          alertText: alertText,
        ),
      ),
    );
  }

  Future<void> _playBips(String warning) async {
    int delayBetweenBips = 950;
    int numberOfBips = 0;

    if (warning.contains('GORDURA')) {
      numberOfBips = 3;
    } else if (warning.contains('SÓDIO')) {
      numberOfBips = 2;
    } else if (warning.contains('AÇÚCAR')) {
      numberOfBips = 1;
    }

    for (int i = 0; i < numberOfBips; i++) {
      try {
        await _player.stop();
        await _player.play(AssetSource('sounds/bip.mp3'),
            mode: PlayerMode.lowLatency);
      } catch (e) {
        if (kDebugMode) {
          print("Erro ao tocar o som: $e");
        }
      }

      if (i < numberOfBips - 1) {
        await Future.delayed(Duration(milliseconds: delayBetweenBips));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // --- 1. CABEÇALHO COM LOGO E CONFIGURAÇÕES ---
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  const SizedBox(width: 55), // Espaço para alinhar a logo
                  Image.asset(
                    'assets/logo.png',
                    height: 100,
                  ),
                  IconButton(
                    icon: const Icon(Icons.settings_outlined,
                        color: AppColors.primary, size: 30),
                    onPressed: () async {
                      final result = await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => SetupPage(
                            visual: visual,
                            vibracao: vibracao,
                            sonoro: sonoro,
                          ),
                        ),
                      );

                      if (result != null && mounted) {
                        setState(() {
                          visual = result['visual'] ?? true;
                          vibracao = result['vibracao'] ?? false;
                          sonoro = result['sonoro'] ?? false;
                        });
                      }
                    },
                  ),
                ],
              ),

              // --- 2. ÁREA DA CÂMERA ---
              Column(
                children: [
                  Transform.translate(
                    offset: const Offset(0, -25),
                    child: Container(
                      height: 220,
                      width: 220,
                      decoration: BoxDecoration(
                        border: Border.all(
                            color: AppColors.primary.withOpacity(0.5),
                            width: 3),
                        borderRadius: BorderRadius.circular(24),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.grey.withOpacity(0.2),
                            spreadRadius: 2,
                            blurRadius: 10,
                            offset: const Offset(0, 5),
                          )
                        ],
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(21),
                        child: _buildCameraPreview(),
                      ),
                    ),
                  ),
                ],
              ),

              // --- 3. RODAPÉ ---
              GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const AboutPage()),
                  );
                },
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: const [
                    Icon(Icons.info_outline, color: AppColors.primary),
                    SizedBox(width: 8),
                    Text(
                      'Sobre o App',
                      style: TextStyle(
                        fontSize: 16,
                        color: AppColors.primary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCameraPreview() {
    if (!_hasPermission) {
      return Container(
        color: Colors.grey[200],
        child: const Center(
          child: Padding(
            padding: EdgeInsets.all(16.0),
            child: Text(
              'Permissão de câmera negada.\nPor favor, habilite nas configurações.',
              style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
          ),
        ),
      );
    }

    if (_controller == null || !_controller!.value.isInitialized) {
      return const Center(
          child: CircularProgressIndicator(color: AppColors.primary));
    }

    return OverflowBox(
      maxHeight: double.infinity,
      child: CameraPreview(_controller!),
    );
  }
}