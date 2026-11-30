import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

import 'data.dart';

void main() => runApp(const DescarteCertoApp());

const primaryGreen = Color(0xFF16834A);
const lightGreen = Color(0xFFE8F6EC);
const background = Color(0xFFF7FAF8);

IconData categoryIcon(String category) {
  switch (category) {
    case 'Eletrônicos': return Icons.devices_other;
    case 'Pilhas': return Icons.battery_charging_full;
    case 'Óleo': return Icons.water_drop_outlined;
    case 'Móveis': return Icons.chair_alt_outlined;
    default: return Icons.recycling;
  }
}

class DescarteCertoApp extends StatelessWidget {
  const DescarteCertoApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'DescarteCerto',
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(seedColor: primaryGreen),
      scaffoldBackgroundColor: background,
      appBarTheme: const AppBarTheme(backgroundColor: background),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
      ),
    ),
    home: const MainPage(),
  );
}

class PointSuggestion {
  PointSuggestion({
    required this.name,
    required this.city,
    required this.category,
    required this.date,
  });

  final String name;
  final String city;
  final String category;
  final String date;

  Map<String, dynamic> toJson() => {
    'name': name,
    'city': city,
    'category': category,
    'date': date,
  };

  factory PointSuggestion.fromJson(Map<String, dynamic> json) => PointSuggestion(
    name: json['name'] as String? ?? '',
    city: json['city'] as String? ?? '',
    category: json['category'] as String? ?? '',
    date: json['date'] as String? ?? '',
  );
}

class MainPage extends StatefulWidget {
  const MainPage({super.key});

  @override
  State<MainPage> createState() => _MainPageState();
}

class _MainPageState extends State<MainPage> {
  final SharedPreferencesAsync _storage = SharedPreferencesAsync();
  final TextEditingController _search = TextEditingController();

  int currentTab = 0;
  String selectedCategory = 'Todos';
  String query = '';
  bool loading = true;
  Set<String> favorites = {};
  List<PointSuggestion> suggestions = [];

  @override
  void initState() {
    super.initState();
    _loadLocalData();
  }

  Future<void> _loadLocalData() async {
    try {
      final savedFavorites = await _storage.getStringList('favorite_point_ids') ?? [];
      final savedSuggestions = await _storage.getString('suggested_points');
      final loadedSuggestions = <PointSuggestion>[];
      if (savedSuggestions != null) {
        final decoded = jsonDecode(savedSuggestions) as List<dynamic>;
        for (final item in decoded) {
          loadedSuggestions.add(PointSuggestion.fromJson(item as Map<String, dynamic>));
        }
      }
      if (!mounted) return;
      setState(() {
        favorites = savedFavorites.toSet();
        suggestions = loadedSuggestions;
        loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => loading = false);
      _message('Não foi possível ler os dados salvos neste aparelho.');
    }
  }

  Future<void> _toggleFavorite(String id) async {
    setState(() {
      if (favorites.contains(id)) {
        favorites.remove(id);
      } else {
        favorites.add(id);
      }
    });
    try {
      await _storage.setStringList('favorite_point_ids', favorites.toList());
    } catch (_) {
      if (mounted) _message('Não foi possível salvar os favoritos.');
    }
  }

  Future<void> _newSuggestion() async {
    final result = await Navigator.of(context).push<PointSuggestion>(
      MaterialPageRoute(builder: (_) => const SuggestionForm()),
    );
    if (result == null || !mounted) return;
    setState(() => suggestions.insert(0, result));
    try {
      await _storage.setString('suggested_points',
          jsonEncode(suggestions.map((s) => s.toJson()).toList()));
      if (mounted) _message('Sugestão salva neste dispositivo.');
    } catch (_) {
      if (mounted) _message('Não foi possível salvar a sugestão.');
    }
  }

  Future<void> _openLink(String url) async {
    try {
      final opened = await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
      if (!opened && mounted) _message('Não foi possível abrir este endereço.');
    } catch (_) {
      if (mounted) _message('Erro ao abrir este endereço.');
    }
  }

  void _message(String message) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  void _showPoints([String category = 'Todos']) {
    _search.clear();
    setState(() {
      selectedCategory = category;
      query = '';
      currentTab = 1;
    });
  }

  void _openPoint(CollectionPoint point) {
    Navigator.push(context, MaterialPageRoute(
      builder: (_) => PointDetailPage(
        point: point,
        initiallyFavorite: favorites.contains(point.id),
        onFavoriteChange: () => _toggleFavorite(point.id),
        onOpenLink: _openLink,
      ),
    ));
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Row(children: [
          Icon(Icons.recycling, color: primaryGreen, size: 28),
          SizedBox(width: 9),
          Text('DescarteCerto', style: TextStyle(fontWeight: FontWeight.bold)),
        ]),
      ),
      body: SafeArea(
        child: loading
            ? const Center(child: CircularProgressIndicator())
            : IndexedStack(index: currentTab, children: [
                _home(),
                _pointList(),
                _guide(),
                _more(),
              ]),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: currentTab,
        onDestinationSelected: (index) => setState(() => currentTab = index),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home), label: 'Início'),
          NavigationDestination(icon: Icon(Icons.place_outlined),
            selectedIcon: Icon(Icons.place), label: 'Pontos'),
          NavigationDestination(icon: Icon(Icons.menu_book_outlined),
            selectedIcon: Icon(Icons.menu_book), label: 'Guia'),
          NavigationDestination(icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person), label: 'Mais'),
        ],
      ),
    );
  }

  Widget _sectionTitle(String title) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 20)),
  );

  Widget _home() => ListView(padding: const EdgeInsets.all(18), children: [
    Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: primaryGreen,
        borderRadius: BorderRadius.circular(22),
      ),
      child: const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Icon(Icons.eco_outlined, size: 36, color: Colors.white),
        SizedBox(height: 12),
        Text('Descarte certo.\nCuide do futuro.',
          style: TextStyle(color: Colors.white, fontSize: 25, fontWeight: FontWeight.bold)),
        SizedBox(height: 10),
        Text('Descubra onde levar resíduos especiais e como prepará-los para coleta.',
          style: TextStyle(color: Colors.white)),
      ]),
    ),
    const SizedBox(height: 24),
    _sectionTitle('O que você precisa descartar?'),
    GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2, crossAxisSpacing: 12,
        mainAxisSpacing: 12, childAspectRatio: 1.7,
      ),
      itemCount: categories.length,
      itemBuilder: (context, index) {
        final category = categories[index];
        return InkWell(
          onTap: () => _showPoints(category),
          borderRadius: BorderRadius.circular(18),
          child: Container(
            decoration: BoxDecoration(
              color: lightGreen, borderRadius: BorderRadius.circular(18),
            ),
            child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
              Icon(categoryIcon(category), color: primaryGreen, size: 30),
              const SizedBox(height: 7),
              Text(category, style: const TextStyle(fontWeight: FontWeight.w600)),
            ]),
          ),
        );
      },
    ),
    const SizedBox(height: 23),
    _sectionTitle('Local de referência'),
    _pointCard(collectionPoints.first),
    const SizedBox(height: 12),
    FilledButton.icon(
      onPressed: () => _showPoints(),
      icon: const Icon(Icons.search),
      label: const Text('Pesquisar pontos de coleta'),
    ),
    const SizedBox(height: 12),
    const Text('Projeto acadêmico: confirme horários e materiais aceitos antes da visita.',
        style: TextStyle(color: Colors.black54, fontSize: 12)),
  ]);

  Widget _pointList() {
    final points = filterPoints(
      points: collectionPoints, category: selectedCategory, query: query,
    );
    return ListView(padding: const EdgeInsets.all(18), children: [
      const Text('Pontos de coleta', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
      const SizedBox(height: 5),
      const Text('Informações com fontes identificadas. Consulte antes de ir.',
          style: TextStyle(color: Colors.black54)),
      const SizedBox(height: 16),
      TextField(
        controller: _search,
        decoration: const InputDecoration(
          hintText: 'Pesquisar local, cidade ou resíduo',
          prefixIcon: Icon(Icons.search),
        ),
        onChanged: (value) => setState(() => query = value),
      ),
      const SizedBox(height: 13),
      SingleChildScrollView(scrollDirection: Axis.horizontal, child: Row(children: [
        for (final category in ['Todos', ...categories])
          Padding(
            padding: const EdgeInsets.only(right: 7),
            child: ChoiceChip(
              label: Text(category),
              selected: selectedCategory == category,
              onSelected: (_) => setState(() => selectedCategory = category),
            ),
          ),
      ])),
      const SizedBox(height: 14),
      Text('${points.length} ponto(s) localizado(s)',
        style: const TextStyle(fontWeight: FontWeight.w600)),
      const SizedBox(height: 10),
      if (points.isEmpty)
        Card(child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(children: [
            const Icon(Icons.info_outline, color: primaryGreen, size: 32),
            const SizedBox(height: 8),
            const Text('Ainda não há um ponto confirmado para este filtro.',
              textAlign: TextAlign.center),
            const SizedBox(height: 8),
            TextButton(
              onPressed: _newSuggestion,
              child: const Text('Sugerir um local para pesquisa'),
            ),
          ]),
        )),
      for (final point in points) _pointCard(point),
    ]);
  }

  Widget _pointCard(CollectionPoint point) => Card(
    margin: const EdgeInsets.only(bottom: 10),
    child: ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      leading: const CircleAvatar(
        backgroundColor: lightGreen,
        child: Icon(Icons.location_on_outlined, color: primaryGreen),
      ),
      title: Text(point.name, style: const TextStyle(fontWeight: FontWeight.w700)),
      subtitle: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const SizedBox(height: 4),
        Text(point.city),
        const SizedBox(height: 4),
        Text(point.categories.join(' • ')),
      ]),
      trailing: const Icon(Icons.chevron_right),
      onTap: () => _openPoint(point),
    ),
  );

  Widget _guide() => ListView(padding: const EdgeInsets.all(18), children: [
    const Text('Guia de descarte', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 24)),
    const SizedBox(height: 8),
    const Text('Dicas rápidas para separar materiais antes de entregá-los.',
      style: TextStyle(color: Colors.black54)),
    const SizedBox(height: 14),
    for (final category in categories)
      Card(
        margin: const EdgeInsets.only(bottom: 12),
        child: ExpansionTile(
          leading: Icon(categoryIcon(category), color: primaryGreen),
          title: Text(category, style: const TextStyle(fontWeight: FontWeight.w700)),
          childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 15),
          children: [
            for (final tip in disposalTips[category]!)
              Padding(
                padding: const EdgeInsets.only(top: 10),
                child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const Icon(Icons.check_circle_outline, color: primaryGreen, size: 18),
                  const SizedBox(width: 10),
                  Expanded(child: Text(tip)),
                ]),
              ),
          ],
        ),
      ),
    const SizedBox(height: 10),
    OutlinedButton.icon(
      onPressed: () => _openLink('https://pld.ima.sc.gov.br/'),
      icon: const Icon(Icons.public),
      label: const Text('Consultar portal ambiental de SC'),
    ),
    const SizedBox(height: 8),
    const Text('Em situações de risco (ex.: baterias estufadas ou danificadas), '
        'procure orientações especializadas.',
      style: TextStyle(fontSize: 12, color: Colors.black54)),
  ]);

  Widget _more() {
    final saved = collectionPoints.where((p) => favorites.contains(p.id)).toList();
    return ListView(padding: const EdgeInsets.all(18), children: [
      const Text('Meu espaço', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 24)),
      const SizedBox(height: 18),
      _sectionTitle('Favoritos'),
      if (saved.isEmpty)
        const Card(child: Padding(padding: EdgeInsets.all(16),
          child: Text('Abra os detalhes de um ponto e toque em Favoritar.'))),
      for (final point in saved) _pointCard(point),
      const SizedBox(height: 15),
      _sectionTitle('Sugestões de pontos'),
      const Text('Estas sugestões são guardadas apenas no seu dispositivo; '
        'não são enviadas automaticamente para nenhuma prefeitura.',
        style: TextStyle(color: Colors.black54, fontSize: 13)),
      const SizedBox(height: 10),
      FilledButton.icon(
        onPressed: _newSuggestion,
        icon: const Icon(Icons.add_location_alt_outlined),
        label: const Text('Sugerir ponto de coleta'),
      ),
      const SizedBox(height: 10),
      if (suggestions.isEmpty)
        const Text('Nenhuma sugestão cadastrada.',
          style: TextStyle(color: Colors.black54)),
      for (final suggestion in suggestions)
        Card(child: ListTile(
          leading: const Icon(Icons.pending_actions, color: primaryGreen),
          title: Text(suggestion.name),
          subtitle: Text('${suggestion.city} • ${suggestion.category}\n${suggestion.date} • Não verificado'),
          isThreeLine: true,
        )),
      const SizedBox(height: 24),
      _sectionTitle('Sobre o projeto'),
      const Text('DescarteCerto é um protótipo acadêmico desenvolvido em Flutter '
        'para a disciplina Desenvolvimento para Plataformas Móveis (UNIDAVI). '
        'A proposta é facilitar o acesso a informações sobre descarte consciente.'),
      const SizedBox(height: 10),
      const Text('Versão 0.2 • Etapa 2',
        style: TextStyle(color: Colors.black54)),
      const SizedBox(height: 10),
      OutlinedButton.icon(
        onPressed: () => _openLink('https://github.com/JoniL-W/descartecerto'),
        icon: const Icon(Icons.code),
        label: const Text('Ver código no GitHub'),
      ),
    ]);
  }
}

class PointDetailPage extends StatefulWidget {
  const PointDetailPage({
    required this.point,
    required this.initiallyFavorite,
    required this.onFavoriteChange,
    required this.onOpenLink,
    super.key,
  });

  final CollectionPoint point;
  final bool initiallyFavorite;
  final Future<void> Function() onFavoriteChange;
  final Future<void> Function(String url) onOpenLink;

  @override
  State<PointDetailPage> createState() => _PointDetailPageState();
}

class _PointDetailPageState extends State<PointDetailPage> {
  late bool favorite;

  @override
  void initState() {
    super.initState();
    favorite = widget.initiallyFavorite;
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Detalhes do ponto')),
    body: ListView(padding: const EdgeInsets.all(20), children: [
      const Icon(Icons.place, color: primaryGreen, size: 66),
      const SizedBox(height: 10),
      Text(widget.point.name,
        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 25)),
      const SizedBox(height: 6),
      Text(widget.point.city, style: const TextStyle(color: Colors.black54)),
      const SizedBox(height: 16),
      _info(Icons.location_on_outlined, 'Endereço', widget.point.address),
      _info(Icons.access_time, 'Horários informados', widget.point.hours),
      _info(Icons.recycling, 'Resíduos aceitos', widget.point.categories.join(', ')),
      _info(Icons.info_outline, 'Descrição', widget.point.description),
      _info(Icons.verified_outlined, 'Fonte', widget.point.sourceName),
      const SizedBox(height: 14),
      FilledButton.icon(
        onPressed: () async {
          final query = '${widget.point.name}, ${widget.point.address}';
          final uri = Uri.https('www.google.com', '/maps/search/', {
            'api': '1', 'query': query,
          });
          await widget.onOpenLink(uri.toString());
        },
        icon: const Icon(Icons.map_outlined),
        label: const Text('Abrir localização no Google Maps'),
      ),
      const SizedBox(height: 9),
      OutlinedButton.icon(
        onPressed: () {
          setState(() => favorite = !favorite);
          widget.onFavoriteChange();
        },
        icon: Icon(favorite ? Icons.favorite : Icons.favorite_border),
        label: Text(favorite ? 'Remover dos favoritos' : 'Adicionar aos favoritos'),
      ),
      const SizedBox(height: 9),
      TextButton.icon(
        onPressed: () => widget.onOpenLink(widget.point.sourceUrl),
        icon: const Icon(Icons.open_in_new),
        label: const Text('Conferir notícia oficial sobre este ponto'),
      ),
      const SizedBox(height: 12),
      const Text('Atenção: este é um protótipo acadêmico. '
        'Horários e itens aceitos podem mudar. Confirme antes de ir.',
        style: TextStyle(color: Colors.black54, fontSize: 12)),
    ]),
  );

  Widget _info(IconData icon, String title, String value) => Padding(
    padding: const EdgeInsets.only(bottom: 16),
    child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Icon(icon, color: primaryGreen),
      const SizedBox(width: 12),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        const SizedBox(height: 3),
        Text(value),
      ])),
    ]),
  );
}

class SuggestionForm extends StatefulWidget {
  const SuggestionForm({super.key});

  @override
  State<SuggestionForm> createState() => _SuggestionFormState();
}

class _SuggestionFormState extends State<SuggestionForm> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _city = TextEditingController();
  String _category = categories.first;

  @override
  void dispose() {
    _name.dispose();
    _city.dispose();
    super.dispose();
  }

  String? _validate(String? value) => value == null || value.trim().isEmpty
      ? 'Preencha este campo.' : null;

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    final now = DateTime.now();
    final date = '${now.day.toString().padLeft(2, '0')}/'
        '${now.month.toString().padLeft(2, '0')}/${now.year}';
    Navigator.pop(context, PointSuggestion(
      name: _name.text.trim(),
      city: _city.text.trim(),
      category: _category,
      date: date,
    ));
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Sugerir ponto')),
    body: Form(
      key: _formKey,
      child: ListView(padding: const EdgeInsets.all(20), children: [
        const Text('Conhece um local de coleta?',
            style: TextStyle(fontSize: 23, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        const Text('Cadastre a sugestão para pesquisa futura. '
          'Ela ficará salva apenas neste aparelho.'),
        const SizedBox(height: 20),
        TextFormField(
          controller: _name,
          validator: _validate,
          decoration: const InputDecoration(labelText: 'Nome do local'),
        ),
        const SizedBox(height: 14),
        TextFormField(
          controller: _city,
          validator: _validate,
          decoration: const InputDecoration(labelText: 'Cidade / bairro'),
        ),
        const SizedBox(height: 14),
        DropdownButtonFormField<String>(
          value: _category,
          decoration: const InputDecoration(labelText: 'Tipo de resíduo'),
          items: [for (final c in categories)
            DropdownMenuItem(value: c, child: Text(c))],
          onChanged: (value) => setState(() => _category = value ?? _category),
        ),
        const SizedBox(height: 20),
        FilledButton.icon(
          onPressed: _save,
          icon: const Icon(Icons.save_outlined),
          label: const Text('Salvar sugestão'),
        ),
      ]),
    ),
  );
}
