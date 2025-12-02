import 'package:flutter/material.dart';
import '../widgets/top_bar.dart';
import '../widgets/bottom_nav.dart';

class VeiculosPage extends StatefulWidget {
  final String fabricante;

  const VeiculosPage({super.key, required this.fabricante});

  @override
  State<VeiculosPage> createState() => _VeiculosPageState();
}

class _VeiculosPageState extends State<VeiculosPage> {
  int currentIndex = 0;
  bool pesquisando = false;

  final List<Map<String, dynamic>> carrosHyundai = [
    {
      "nome": "Novo Hyundai Creta",
      "img": "assets/creta.png",
    },
    {
      "nome": "Hyundai HB20 1.0 tgdi",
      "img": "assets/hb20.png",
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          TopBar(title: widget.fabricante),

          const SizedBox(height: 10),

          // Campo de pesquisa
          GestureDetector(
            onTap: () {
              setState(() {
                pesquisando = !pesquisando;
              });
            },
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 20),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: Colors.grey.shade200,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  const Icon(Icons.search, color: Colors.black),
                  const SizedBox(width: 10),
                  Text(
                    pesquisando
                        ? "Pesquisando..."
                        : "Clique aqui para pesquisar",
                    style: const TextStyle(fontSize: 16),
                  ),
                  const Spacer(),
                  const Icon(Icons.close),
                ],
              ),
            ),
          ),

          const SizedBox(height: 20),

          const Text(
            "Selecione seu Veículo",
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),

          const SizedBox(height: 20),

          Expanded(
            child: ListView(
              children: carrosHyundai.map((carro) {
                return Column(
                  children: [
                    Image.asset(carro["img"], width: 280),
                    const SizedBox(height: 10),
                    Text(
                      carro["nome"],
                      style: const TextStyle(
                          fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 25),
                  ],
                );
              }).toList(),
            ),
          ),
        ],
      ),

      // Rodapé
      bottomNavigationBar: BottomNavBar(
        currentIndex: currentIndex,
        onTap: (i) {
          setState(() => currentIndex = i);
        },
      ),
    );
  }
}
