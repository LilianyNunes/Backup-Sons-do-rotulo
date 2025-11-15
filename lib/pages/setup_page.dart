import 'package:flutter/material.dart';
// 1. IMPORTAR O SEU ARQUIVO DE CORES
import 'package:sons_do_rotulo_novo/styles/app_colors.dart';

class SetupPage extends StatefulWidget {
  final bool visual;
  final bool vibracao;
  final bool sonoro;

  const SetupPage({
    super.key,
    required this.visual,
    required this.vibracao,
    required this.sonoro,
  });

  @override
  State<SetupPage> createState() => _SetupPageState();
}

class _SetupPageState extends State<SetupPage> {
  late bool visual;
  late bool vibracao;
  late bool sonoro;

  @override
  void initState() {
    super.initState();
    visual = widget.visual;
    vibracao = widget.vibracao;
    sonoro = widget.sonoro;
  }

  void _salvarConfiguracoes() {
    Navigator.pop(context, {
      'visual': visual,
      'vibracao': vibracao,
      'sonoro': sonoro,
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // 2. APLICAR A COR DE FUNDO PADRÃO
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Configurações'),
        // 3. ESTILIZAR A APPBAR COM A COR PRIMÁRIA
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white, // Garante que o título e o ícone de voltar fiquem brancos
        elevation: 0, // Remove a sombra para um visual mais limpo
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            const SizedBox(height: 20),
            SwitchListTile(
              title: const Text(
                'Alerta Visual', 
                style: TextStyle(color: AppColors.textDark, fontSize: 16)
              ),
              value: visual,
              // 4. MUDAR A COR DO SWITCH QUANDO ESTIVER ATIVO
              activeColor: AppColors.primary,
              onChanged: (value) => setState(() => visual = value),
            ),
            SwitchListTile(
              title: const Text(
                'Alerta com Vibração', 
                style: TextStyle(color: AppColors.textDark, fontSize: 16)
              ),
              value: vibracao,
              activeColor: AppColors.primary,
              onChanged: (value) => setState(() => vibracao = value),
            ),
            SwitchListTile(
              title: const Text(
                'Alerta Sonoro', 
                style: TextStyle(color: AppColors.textDark, fontSize: 16)
              ),
              value: sonoro,
              activeColor: AppColors.primary,
              onChanged: (value) => setState(() => sonoro = value),
            ),
            const Spacer(), // Usa o espaço restante para empurrar o botão para baixo
            ElevatedButton(
              onPressed: _salvarConfiguracoes,
              // 5. ESTILIZAR O BOTÃO PARA USAR AS CORES DO APP
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                minimumSize: const Size(double.infinity, 50), // Faz o botão ocupar a largura toda
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                textStyle: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              child: const Text('Salvar'),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}