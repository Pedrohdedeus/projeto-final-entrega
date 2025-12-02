// lib/pages/home_page.dart
import 'package:flutter/material.dart';
import '../widgets/top_bar.dart';
import '../widgets/bottom_nav.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: TopBar(title: 'Infocar'),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Selecione a marca:",
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            Expanded(
              child: GridView.count(
                crossAxisCount: 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                children: const [
                  // Substitua pelos nomes das imagens que você tem
                  _LogoItem(imgPath: 'assets/images/fiatlogo.png', label: 'FIAT'),
                  _LogoItem(imgPath: 'assets/images/chevrolet.jpg', label: 'Chevrolet'),
                  _LogoItem(imgPath: 'assets/images/hyundai_logo.png', label: 'Hyundai'),
                  _LogoItem(imgPath: 'assets/images/vw_logo.png', label: 'Volkswagen'),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: BottomNav(
        selectedIndex: currentIndex,
        onTap: (i) {
          setState(() => currentIndex = i);
          // se quiser navegar ao tocar, implemente lógica aqui.
        },
      ),
    );
  }
}

class _LogoItem extends StatelessWidget {
  final String imgPath;
  final String label;
  const _LogoItem({required this.imgPath, required this.label, super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Image.asset(imgPath, width: 80, height: 80, fit: BoxFit.contain),
          const SizedBox(height: 10),
          Text(label, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}
