import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:sons_do_rotulo_novo/styles/app_colors.dart';

class AboutPage extends StatelessWidget {
  const AboutPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Sobre'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const Text(
              'Este projeto é apoiado por:',
              style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textDark),
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                Image.asset('assets/logo_fapeg.png', width: 100),
                Image.asset('assets/logo_ifgoiano.png', width: 100),
              ],
            ),
            const SizedBox(height: 30),
            Divider(color: Colors.grey.shade300),
            const SizedBox(height: 10),
            const Text(
              'Desenvolvido por:',
              style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textDark),
            ),
            const SizedBox(height: 16),
            DeveloperCard(
              name: 'Liliany Nunes',
              imagePath: 'assets/dev_liliany.jpg',
              linkedinUrl: 'https://www.linkedin.com/in/lilianynunes/',
            ),
            const SizedBox(height: 16),
            DeveloperCard(
              name: 'Athos Ferreira',
              imagePath: 'assets/dev_athos.jpeg',
              linkedinUrl:
                  'https://www.linkedin.com/in/athos-ferreira-duarte-972549184/',
            ),
          ],
        ),
      ),
    );
  }
}

class DeveloperCard extends StatelessWidget {
  final String name;
  final String imagePath;
  final String linkedinUrl;

  const DeveloperCard({
    super.key,
    required this.name,
    required this.imagePath,
    required this.linkedinUrl,
  });

  Future<void> _launchLinkedIn(BuildContext context) async {
    final Uri linkedinUri = Uri.parse(linkedinUrl);
    try {
      if (await canLaunchUrl(linkedinUri)) {
        await launchUrl(linkedinUri);
      } else {
        throw 'Could not launch $linkedinUrl';
      }
    } catch (e) {
      // Correção para o aviso 'use_build_context_synchronously'
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Não foi possível abrir o LinkedIn')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      shadowColor: AppColors.primary.withOpacity(0.2),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            ClipOval(
              child: Image.asset(
                imagePath,
                width: 80,
                height: 80,
                fit: BoxFit.cover,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: AppColors.primary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      QrImageView(
                        data: linkedinUrl,
                        version: QrVersions.auto,
                        size: 80,
                      ),
                      const SizedBox(width: 16),
                      GestureDetector(
                        onTap: () => _launchLinkedIn(context),
                        child: CircleAvatar(
                          radius: 25,
                          backgroundImage: const NetworkImage(
                            'https://upload.wikimedia.org/wikipedia/commons/c/ca/LinkedIn_logo_initials.png',
                          ),
                          backgroundColor: Colors.transparent,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}