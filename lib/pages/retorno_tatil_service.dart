import 'package:vibration/vibration.dart';

class RetornoTatil {
  // vibração para AÇÚCAR
  static Future<void> alertaAcucar() async {
    if (await Vibration.hasVibrator()) {
      Vibration.vibrate(duration: 400);
    }
  }

  // vibrações para SÓDIO
  static Future<void> alertaSodio() async {
    if (await Vibration.hasVibrator()) {
      Vibration.vibrate(pattern: [100, 300, 700, 300]);
    }
  }

  // vibrações para GORDURA
  static Future<void> alertaGordura() async {
    if (await Vibration.hasVibrator()) {
      Vibration.vibrate(pattern: [100, 300, 700, 300, 700, 300]);
    }
  }
}