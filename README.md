# DescarteCerto - Flutter - Etapa 2

Projeto academico de extensao da disciplina **Desenvolvimento para Plataformas Moveis (UNIDAVI)**.

O DescarteCerto orienta sobre descarte de eletronicos, pilhas, oleo de cozinha e moveis e ajuda a encontrar pontos de coleta com origem identificada.

## Novidades da versao 0.2

- Tela inicial com quatro categorias e navegação inferior.
- Busca textual sem diferenciar acentos e filtro por residuo.
- **Ecoponto Parque do Farol (Rio do Sul/SC)**, com informacoes de fonte municipal.
- Detalhes do ponto, horario informado e link para noticia da prefeitura.
- Abertura de pesquisa de endereco no Google Maps (mapa externo).
- Favoritos persistidos localmente no dispositivo.
- Guia de descarte com dicas por categoria.
- Formulario para sugestao de pontos, salvo **apenas localmente**.
- Testes automatizados das regras de busca e filtro em `test/data_test.dart`.

## Como executar no VS Code

> Abra a pasta do projeto que contem `pubspec.yaml`.

```powershell
flutter doctor
flutter pub get
flutter run -d chrome
```

Se ainda nao existirem as pastas `android` ou `web`:

```powershell
flutter create --platforms=android,web .
flutter pub get
flutter run -d chrome
```

Testes:

```powershell
flutter test
flutter analyze
```

O Flutter SDK nao estava disponivel no ambiente em que este pacote foi preparado, por isso os comandos acima **precisam ser executados no seu PC**. Nao afirme que os testes passaram antes de executa-los.

## Fontes dos pontos

- Prefeitura de Rio do Sul (09/04/2026): [Ecoponto Parque do Farol](https://www.riodosul.sc.gov.br/cidadao/noticia/rio-do-sul-tera-ponto-para-entrega-de-residuos-especiais-e-reciclaveis).
- Portal ambiental de SC (IMA): https://pld.ima.sc.gov.br/

As informacoes devem ser reconfirmadas antes do uso publico. A categoria **Moveis** nao possui um ponto confirmado nesta versao e, por isso, mostra um estado vazio.

## Limitacoes importantes

- Nenhum cadastro compartilhado ou servidor foi implementado.
- Favoritos e sugestoes sao dados locais, nao ficam sincronizados entre usuarios.
- O botao do mapa abre **Google Maps externamente** por pesquisa de endereco; nao existe mapa embutido.
- Dados do Ecoponto sao publicados em abril de 2026; horarios e materiais podem mudar.
- Nao ha autenticacao, geolocalizacao em tempo real ou moderacao de sugestoes.

## Estrutura principal

- `lib/main.dart`: interface, navegacao, formularios e preferencias locais.
- `lib/data.dart`: dados do ponto, categorias, guia e filtros.
- `test/data_test.dart`: testes das regras de busca.
- `pubspec.yaml`: dependencias do projeto.

## Entrega final

Prazo do PDF: **01/12/2026**. Anexar no Classroom: documentos do planejamento/idealizacao, link do GitHub, arquivos da apresentacao e video de ate 3 minutos. Todos os integrantes devem marcar a atividade como entregue.

Repositorio: https://github.com/JoniL-W/descartecerto
