// visual_feedback_page.dart
import 'package:flutter/material.dart';
import 'dart:async';

class VisualFeedbackPage extends StatefulWidget {
  final Color feedbackColor;
  final String alertText; // Adicionando a propriedade para o texto do alerta

  const VisualFeedbackPage({
    super.key,
    required this.feedbackColor,
    this.alertText = 'Alerta', // Valor padrão, caso não seja passado
  });

  @override
  State<VisualFeedbackPage> createState() => _VisualFeedbackPageState();
}

class _VisualFeedbackPageState extends State<VisualFeedbackPage> {
  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(seconds: 5), () {
      if (mounted) Navigator.pop(context);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: widget.feedbackColor,
      body: SafeArea(
        child: Stack(
          children: [
            Positioned(
              top: 16,
              left: 16,
              child: IconButton(
                icon: const Icon(Icons.arrow_back, color: Colors.white, size: 30),
                onPressed: () => Navigator.pop(context),
              ),
            ),
            Center( // Usando Center para centralizar o texto
              child: Text(
                widget.alertText, // Usando o texto do alerta passado para o widget
                style: const TextStyle(
                  fontSize: 28,
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center, // Centraliza o texto horizontalmente
              ),
            ),
          ],
        ),
      ),
    );
  }
}