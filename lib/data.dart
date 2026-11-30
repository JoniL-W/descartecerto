// Informacoes selecionadas para demonstrar o projeto academico.
// A situacao dos pontos deve ser reconfirmada antes do uso publico.
class CollectionPoint {
  const CollectionPoint({
    required this.id,
    required this.name,
    required this.city,
    required this.address,
    required this.categories,
    required this.hours,
    required this.description,
    required this.sourceUrl,
    required this.sourceName,
  });

  final String id;
  final String name;
  final String city;
  final String address;
  final List<String> categories;
  final String hours;
  final String description;
  final String sourceUrl;
  final String sourceName;
}

const categories = ['Eletrônicos', 'Pilhas', 'Óleo', 'Móveis'];

const collectionPoints = [
  CollectionPoint(
    id: 'parque_farol',
    name: 'Ecoponto Parque do Farol',
    city: 'Rio do Sul - SC',
    address: 'Travessa Tupi, bairro Canoas, Parque do Farol, Rio do Sul - SC',
    categories: ['Eletrônicos', 'Pilhas', 'Óleo'],
    hours: 'Seg. a sáb.: 9h40–13h e 14h30–18h30 (informado em 2026)',
    description: 'Recebe eletroeletrônicos de pequeno e médio porte, pilhas, '
        'baterias, óleo de cozinha usado e outros recicláveis. '
        'Consulte o atendimento e confirme a aceitação antes de se deslocar.',
    sourceUrl: 'https://www.riodosul.sc.gov.br/cidadao/noticia/'
        'rio-do-sul-tera-ponto-para-entrega-de-residuos-especiais-e-reciclaveis',
    sourceName: 'Prefeitura de Rio do Sul, 09/04/2026',
  ),
];

String normalizeText(String value) {
  var result = value.toLowerCase().trim();
  const accents = {
    'á':'a','à':'a','â':'a','ã':'a','ä':'a',
    'é':'e','ê':'e','è':'e','ë':'e',
    'í':'i','ì':'i','î':'i','ï':'i',
    'ó':'o','ô':'o','õ':'o','ò':'o','ö':'o',
    'ú':'u','ù':'u','û':'u','ü':'u','ç':'c',
  };
  accents.forEach((from, to) { result = result.replaceAll(from, to); });
  return result;
}

List<CollectionPoint> filterPoints({
  required List<CollectionPoint> points,
  required String category,
  required String query,
}) {
  final search = normalizeText(query);
  return points.where((point) {
    final matchesCategory = category == 'Todos' ||
        point.categories.contains(category);
    final searchable = normalizeText([
      point.name, point.city, point.address, ...point.categories,
    ].join(' '));
    return matchesCategory && (search.isEmpty || searchable.contains(search));
  }).toList();
}

const disposalTips = <String, List<String>>{
  'Eletrônicos': [
    'Faça backup dos arquivos importantes e apague os dados pessoais antes de entregar.',
    'Separe cabos, aparelhos e acessórios e confirme quais itens são aceitos no ponto.',
    'Não descarte eletrônicos no lixo comum.',
  ],
  'Pilhas': [
    'Guarde pilhas e baterias usadas em recipiente seco até levá-las a um coletor.',
    'Não abra, perfure ou tente desmontar baterias.',
    'Em caso de vazamento ou dano, procure orientação especializada.',
  ],
  'Óleo': [
    'Deixe o óleo de cozinha usado esfriar completamente.',
    'Transfira para uma garrafa resistente e bem fechada.',
    'Não despeje o óleo na pia, no solo ou na rede de esgoto.',
  ],
  'Móveis': [
    'Considere doar ou reaproveitar móveis ainda em boas condições.',
    'Para móveis inutilizáveis, consulte a coleta de volumosos da prefeitura.',
    'Não deixe móveis na calçada sem autorização ou agendamento.',
  ],
};
