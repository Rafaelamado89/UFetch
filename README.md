# U-Fetch — Arquiteturas Móveis 2026/27 (Flutter)

Aplicação de notícias por categorias, com pesquisa, filtro por idioma, favoritos
persistentes e interface em Português/Inglês.

## 1. Preparar o projeto (só na primeira vez)

Nesta pasta (`U-Fetch`), abre um terminal e corre:

```bash
flutter create . --platforms android --project-name u_fetch --org pt.isec.amov
flutter pub get
```

O `flutter create .` só gera os ficheiros que faltam (pasta `android/`, gradle, ícones…).
Não substitui o `lib/`, o `pubspec.yaml` nem o `AndroidManifest.xml` (que já tem a
permissão de INTERNET e o `<queries>` necessário para abrir links).
Com `--platforms android` não são criadas as pastas `ios/`, `web/`, etc.

## 2. Correr

**Modo demonstração (sem chave):**

```bash
flutter run
```

Mostra notícias de exemplo para testar todos os ecrãs sem gastar pedidos da API.

**Com a API real (GNews):**

1. Cria uma conta grátis em https://gnews.io/ e copia a chave.
2. Copia `env.example.json` para `env.json` e coloca lá a chave.
3. Corre:

```bash
flutter run --dart-define-from-file=env.json
```

No Android Studio: *Run → Edit Configurations → Additional run args* →
`--dart-define-from-file=env.json`.

A chave **não** está no código fonte: é injetada em tempo de compilação e o
`env.json` está no `.gitignore`.

## 3. Estrutura

```
lib/
├── main.dart                  # arranque, tratamento global de erros
├── app.dart                   # MaterialApp, temas, idioma (dispositivo/manual)
├── config/api_config.dart     # URL base, timeout, chave via --dart-define
├── l10n/app_strings.dart      # textos PT/EN
├── models/                    # Article, NewsCategory
├── services/                  # GNewsService (HTTP), DemoNewsService, NewsException
├── repositories/              # LocalStorage (SharedPreferences)
├── state/                     # AppController (ChangeNotifier) + AppScope
├── screens/                   # Home, Categorias, Lista/Pesquisa, Detalhe, Favoritos, Definições
├── widgets/                   # cartões, carrossel, estados (loading/erro/vazio), logo
└── utils/                     # formatação de datas, abrir links
```

## 4. Requisitos do enunciado → onde estão

| Requisito | Implementação |
|---|---|
| Home (nome, grafismo, destaques, últimas, acesso a categorias/favoritos) | `screens/home_screen.dart` |
| Categorias (lista persistida) | `screens/categories_screen.dart`, `models/news_category.dart` |
| Lista de notícias, refresh, pesquisa | `screens/news_list_screen.dart` |
| Detalhe (fonte, autor, data/hora, link original, favorito, aviso de conteúdo parcial) | `screens/news_detail_screen.dart` |
| Favoritos persistentes (offline, entre sessões) | `screens/favorites_screen.dart`, `repositories/local_storage.dart` |
| Pesquisa e filtro por idioma, mensagem sem resultados | `news_list_screen.dart`, `widgets/language_filter_button.dart` |
| Definições, PT/EN, idioma inicial do dispositivo, preferência guardada | `screens/settings_screen.dart`, `app.dart` |
| Navigator + BottomNavigationBar (NavigationRail em landscape) | `screens/main_shell.dart` |
| API REST + erros (sem Internet, timeout, chave inválida, limite, resposta inválida) | `services/news_service.dart`, `widgets/state_views.dart` |
| Portrait/Landscape | listas → grelhas, detalhe em duas colunas, NavigationRail |
| Acessibilidade | `Semantics`, `tooltip`, `semanticLabel`, cabeçalhos, live regions, escala de texto |

## 5. Antes de submeter

```bash
flutter clean
```

Apagar (se existirem) `ios/`, `macos/`, `windows/`, `linux/`, `web/` e **não** incluir o
`env.json`. Nome do ZIP: `AMOV.Flutter.2627.<n1>.<n2>.zip` (com o relatório em PDF).
