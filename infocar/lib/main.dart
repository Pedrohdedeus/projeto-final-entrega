// lib/main.dart
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

// ------------------------- MOCK DATA -------------------------
final mockData = {
  "brands": [
    {
      "id": "hyundai",
      "name": "HYUNDAI",
      "color": 0xFF1E88E5,
      "models": [
        {
          "id": "creta",
          "name": "Novo Hyundai Creta",
          "color": 0xFF1565C0,
          "categories": [
            {
              "title": "Óleo do motor",
              "content":
                  "- Óleo recomendado: 5W-30 sintético.\n- Troca a cada 10.000 km (ver manual)."
            }
          ]
        },
        {
          "id": "hb20",
          "name": "Hyundai HB20 1.0 TGDI",
          "color": 0xFF0D47A1,
          "categories": [
            {
              "title": "Fluido de câmbio automático",
              "content":
                  "- Fluido recomendado: ATF SP-IV (original Hyundai).\n- Troca recomendada: a cada 40.000 a 60.000 km."
            },
            {
              "title": "Suspensão e amortecedores",
              "content":
                  "- Verificar vazamentos, ruídos e desgaste. Substituir conforme diagnóstico."
            }
          ]
        }
      ]
    },
    {
      "id": "fiat",
      "name": "FIAT",
      "color": 0xFFB71C1C,
      "models": []
    },
    {
      "id": "vw",
      "name": "VOLKSWAGEN",
      "color": 0xFF0B6623,
      "models": []
    },
    {
      "id": "chev",
      "name": "CHEVROLET",
      "color": 0xFF37474F,
      "models": []
    }
  ]
};

// ------------------------- MODELS -------------------------
class Category {
  final String title;
  final String content;
  Category({required this.title, required this.content});

  factory Category.fromJson(Map<String, dynamic> json) {
    return Category(title: json['title'] ?? '', content: json['content'] ?? '');
  }
}

class VehicleModel {
  final String id;
  final String name;
  final Color color;
  final List<Category> categories;

  VehicleModel({
    required this.id,
    required this.name,
    required this.color,
    required this.categories,
  });

  factory VehicleModel.fromJson(Map<String, dynamic> json) {
    var cats = <Category>[];
    if (json['categories'] != null) {
      cats = (json['categories'] as List)
          .map((c) => Category.fromJson(Map<String, dynamic>.from(c)))
          .toList();
    }
    return VehicleModel(
      id: json['id'],
      name: json['name'],
      color: Color(json['color']),
      categories: cats,
    );
  }
}

class Brand {
  final String id;
  final String name;
  final Color color;
  final List<VehicleModel> models;

  Brand({
    required this.id,
    required this.name,
    required this.color,
    required this.models,
  });

  factory Brand.fromJson(Map<String, dynamic> json) {
    var mods = <VehicleModel>[];
    if (json['models'] != null) {
      mods = (json['models'] as List)
          .map((m) => VehicleModel.fromJson(Map<String, dynamic>.from(m)))
          .toList();
    }

    return Brand(
      id: json['id'],
      name: json['name'],
      color: Color(json['color']),
      models: mods,
    );
  }
}

// ------------------------- APP -------------------------
void main() {
  runApp(InfoCarApp());
}

class InfoCarApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'InfoCar',
      theme: ThemeData(primarySwatch: Colors.blue),
      debugShowCheckedModeBanner: false,
      home: SplashWrapper(),
    );
  }
}

// ------------------------- SPLASH + LOGIN WRAPPER -------------------------
class SplashWrapper extends StatefulWidget {
  @override
  _SplashWrapperState createState() => _SplashWrapperState();
}

class _SplashWrapperState extends State<SplashWrapper> {
  bool loading = true;
  bool logged = false;
  String? userEmail;

  @override
  void initState() {
    super.initState();
    _checkLogin();
  }

  Future<void> _checkLogin() async {
    final prefs = await SharedPreferences.getInstance();
    final stored = prefs.getString('infocar_user_email');

    await Future.delayed(Duration(milliseconds: 700));

    setState(() {
      loading = false;
      logged = stored != null;
      userEmail = stored;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return Scaffold(
        backgroundColor: Colors.white,
        body: Center(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            _LogoLarge(),
            SizedBox(height: 12),
            CircularProgressIndicator(),
          ]),
        ),
      );
    }

    if (!logged) {
      return LoginScreen(
        onLogin: (email) {
          setState(() {
            logged = true;
            userEmail = email;
          });
        },
      );
    }

    return HomeScreen();
  }
}

// ------------------------- LOGIN SCREEN -------------------------
class LoginScreen extends StatefulWidget {
  final void Function(String email) onLogin;
  LoginScreen({required this.onLogin});

  @override
  _LoginScreenState createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _email = TextEditingController();
  final _pass = TextEditingController();
  bool loading = false;
  String? error;

  Future<void> _doLogin() async {
    final email = _email.text.trim();
    final pass = _pass.text;

    setState(() => error = null);

    if (!email.contains('@') || pass.length < 4) {
      setState(() => error =
          'Por favor insira e-mail válido e senha mínima de 4 caracteres.');
      return;
    }

    setState(() => loading = true);

    await Future.delayed(Duration(milliseconds: 700));

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('infocar_user_email', email);

    setState(() => loading = false);

    widget.onLogin(email);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      body: SafeArea(
        child: Column(
          children: [
            Container(
              height: 64,
              color: Colors.black,
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  Icon(Icons.menu, color: Colors.white),
                  SizedBox(width: 12),
                  Text('Infocar',
                      style: TextStyle(color: Colors.white, fontSize: 18)),
                  Spacer(),
                  CircleAvatar(child: Icon(Icons.person)),
                ],
              ),
            ),
            SizedBox(height: 18),
            _LogoLarge(),
            SizedBox(height: 18),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                children: [
                  TextField(
                    controller: _email,
                    decoration: InputDecoration(
                        labelText: 'E-mail', border: OutlineInputBorder()),
                  ),
                  SizedBox(height: 12),
                  TextField(
                    controller: _pass,
                    decoration: InputDecoration(
                        labelText: 'Senha', border: OutlineInputBorder()),
                    obscureText: true,
                  ),
                  SizedBox(height: 8),
                  if (error != null)
                    Text(error!, style: TextStyle(color: Colors.red)),
                  SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: loading ? null : _doLogin,
                      child: loading
                          ? SizedBox(
                              height: 16,
                              width: 16,
                              child: CircularProgressIndicator(
                                  strokeWidth: 2, color: Colors.white),
                            )
                          : Text('Entrar'),
                    ),
                  ),
                ],
              ),
            )
          ],
        ),
      ),
    );
  }
}

// ------------------------- HOME SCREEN -------------------------
class HomeScreen extends StatelessWidget {
  final List<Brand> brands = (mockData['brands'] ?? [])
      .map<Map<String, dynamic>>((e) => Map<String, dynamic>.from(e))
      .map<Brand>((b) => Brand.fromJson(b))
      .toList();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Container(
              height: 64,
              color: Colors.black,
              padding: EdgeInsets.symmetric(horizontal: 14),
              child: Row(
                children: [
                  Icon(Icons.menu, color: Colors.white),
                  SizedBox(width: 10),
                  Text('Infocar',
                      style: TextStyle(color: Colors.white, fontSize: 18)),
                  Spacer(),
                  CircleAvatar(
                    radius: 16,
                    backgroundColor: Colors.grey[300],
                    child: Icon(Icons.person, color: Colors.black),
                  )
                ],
              ),
            ),

            Padding(
              padding: EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              child: Card(
                child: Container(
                  padding: EdgeInsets.all(14),
                  width: double.infinity,
                  child: Column(
                    children: [
                      Text("Bem vindo!",
                          style: TextStyle(
                              fontSize: 18, fontWeight: FontWeight.bold)),
                      SizedBox(height: 6),
                      Text(
                        'Dúvidas mecânicas? Selecione o fabricante do seu veículo',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.black54),
                      )
                    ],
                  ),
                ),
              ),
            ),

            Expanded(
              child: ListView.separated(
                padding: EdgeInsets.only(bottom: 88),
                itemCount: brands.length,
                separatorBuilder: (_, __) => Divider(height: 1),
                itemBuilder: (context, index) {
                  final brand = brands[index];
                  return InkWell(
                    onTap: () {
                      Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) => ModelsScreen(brand: brand)));
                    },
                    child: Container(
                      padding:
                          EdgeInsets.symmetric(horizontal: 12, vertical: 18),
                      child: Row(
                        children: [
                          Container(
                            width: 72,
                            height: 52,
                            decoration: BoxDecoration(
                                color: brand.color.withOpacity(0.12),
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(color: brand.color)),
                            child: Center(
                                child: Text(
                              brand.name.split(' ').first,
                              style: TextStyle(
                                  color: brand.color,
                                  fontWeight: FontWeight.bold),
                            )),
                          ),
                          SizedBox(width: 14),
                          Text(brand.name,
                              style: TextStyle(
                                  fontSize: 16, fontWeight: FontWeight.bold)),
                          Spacer(),
                          Icon(Icons.arrow_forward_ios, size: 16)
                        ],
                      ),
                    ),
                  );
                },
              ),
            )
          ],
        ),
      ),
      bottomNavigationBar: _buildBottomNavStyled(),
    );
  }
}

// ------------------------- MODELS SCREEN -------------------------
class ModelsScreen extends StatefulWidget {
  final Brand brand;

  ModelsScreen({required this.brand});

  @override
  _ModelsScreenState createState() => _ModelsScreenState();
}

class _ModelsScreenState extends State<ModelsScreen> {
  late List<VehicleModel> displayed;
  final TextEditingController searchCtrl = TextEditingController();

  @override
  void initState() {
    displayed = widget.brand.models;
    searchCtrl.addListener(_onSearch);
    super.initState();
  }

  void _onSearch() {
    final q = searchCtrl.text.toLowerCase();

    setState(() {
      if (q.isEmpty) {
        displayed = widget.brand.models;
      } else {
        displayed = widget.brand.models
            .where((m) => m.name.toLowerCase().contains(q))
            .toList();
      }
    });
  }

  @override
  void dispose() {
    searchCtrl.removeListener(_onSearch);
    searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: PreferredSize(
        preferredSize: Size.fromHeight(64),
        child: Container(
          color: Colors.white,
          padding: EdgeInsets.only(top: 10, left: 6, right: 6),
          child: SafeArea(
            child: Row(
              children: [
                IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: Icon(Icons.arrow_back)),
                Expanded(
                    child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Selecione seu Veículo',
                        style: TextStyle(
                            fontSize: 18, fontWeight: FontWeight.bold)),
                    SizedBox(height: 4),
                    Text(widget.brand.name,
                        style: TextStyle(color: Colors.grey))
                  ],
                )),
                CircleAvatar(
                  radius: 16,
                  backgroundColor: Colors.grey[300],
                  child: Icon(Icons.person),
                )
              ],
            ),
          ),
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: EdgeInsets.all(12),
            child: TextField(
              controller: searchCtrl,
              decoration: InputDecoration(
                hintText: 'Clique aqui para pesquisar',
                prefixIcon: Icon(Icons.search),
                suffixIcon: searchCtrl.text.isNotEmpty
                    ? IconButton(
                        icon: Icon(Icons.clear),
                        onPressed: () => searchCtrl.clear())
                    : null,
                border:
                    OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                filled: true,
                fillColor: Colors.white,
              ),
            ),
          ),
          Expanded(
            child: displayed.isEmpty
                ? Center(child: Text('Nenhum modelo encontrado'))
                : ListView.builder(
                    padding: EdgeInsets.only(bottom: 88),
                    itemCount: displayed.length,
                    itemBuilder: (context, index) {
                      final model = displayed[index];
                      return GestureDetector(
                        onTap: () {
                          Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (_) =>
                                      VehicleScreen(model: model)));
                        },
                        child: Card(
                          margin:
                              EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          child: Padding(
                            padding: EdgeInsets.all(12),
                            child: Row(
                              children: [
                                Container(
                                  width: 110,
                                  height: 70,
                                  decoration: BoxDecoration(
                                    color: model.color.withOpacity(0.12),
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(color: model.color),
                                  ),
                                  child: Center(
                                    child: Icon(Icons.directions_car,
                                        size: 36, color: model.color),
                                  ),
                                ),
                                SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    model.name,
                                    style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          )
        ],
      ),
      bottomNavigationBar: _buildBottomNavStyled(),
    );
  }
}

// ------------------------- VEHICLE SCREEN -------------------------
class VehicleScreen extends StatelessWidget {
  final VehicleModel model;

  VehicleScreen({required this.model});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(model.name),
        backgroundColor: Colors.black,
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            SizedBox(height: 12),
            Padding(
              padding: EdgeInsets.all(12),
              child: Container(
                height: 170,
                decoration: BoxDecoration(
                    color: model.color.withOpacity(0.10),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: model.color)),
                child: Center(
                    child: Icon(Icons.directions_car,
                        size: 84, color: model.color)),
              ),
            ),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 14),
              child: Text(
                'Veja abaixo os principais itens de manutenção conforme manual do veículo',
                style: TextStyle(color: Colors.black54),
              ),
            ),
            SizedBox(height: 12),
            ListView.builder(
              shrinkWrap: true,
              physics: NeverScrollableScrollPhysics(),
              itemCount: model.categories.length,
              itemBuilder: (context, index) {
                final cat = model.categories[index];
                return Padding(
                  padding:
                      EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  child: Card(
                    child: ExpansionTile(
                      title: Text(cat.title,
                          style: TextStyle(fontWeight: FontWeight.w600)),
                      children: [
                        Padding(
                            padding: EdgeInsets.all(12),
                            child: Text(cat.content)),
                      ],
                    ),
                  ),
                );
              },
            ),
            SizedBox(height: 30)
          ],
        ),
      ),
      bottomNavigationBar: _buildBottomNavStyled(),
    );
  }
}

// ------------------------- BOTTOM NAV BAR -------------------------
Widget _buildBottomNavStyled() {
  return BottomAppBar(
    color: Colors.transparent,
    elevation: 0,
    child: Container(
      height: 84,
      alignment: Alignment.bottomCenter,
      child: Container(
        margin: EdgeInsets.symmetric(horizontal: 18),
        height: 62,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(34),
          boxShadow: [
            BoxShadow(
                color: Colors.black.withOpacity(0.12),
                blurRadius: 8,
                offset: Offset(0, 3))
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            IconButton(onPressed: () {}, icon: Icon(Icons.home)),
            IconButton(onPressed: () {}, icon: Icon(Icons.search)),
            IconButton(onPressed: () {}, icon: Icon(Icons.settings)),
          ],
        ),
      ),
    ),
  );
}

// ------------------------- LOGO WIDGET -------------------------
class _LogoLarge extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Column(children: [
      Container(
        width: 120,
        height: 60,
        decoration: BoxDecoration(
            color: Colors.blue[800], borderRadius: BorderRadius.circular(6)),
        child: Center(
            child: Text('InfoCar',
                style: TextStyle(color: Colors.white, fontSize: 20))),
      ),
      SizedBox(height: 6),
      Text(
        'INFORMAÇÕES SIMPLIFICADAS DE MANUTENÇÃO',
        style: TextStyle(fontSize: 11, color: Colors.black54),
      )
    ]);
  }
}
