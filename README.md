# Minha Biblioteca

Aplicativo Flutter para organizar a lista pessoal de livros (título, autor, situação e foto da capa).
Trabalho final de Desenvolvimento Mobile II.

## Funcionalidades
- Login, cadastro, sessão e logout (Firebase Authentication, e-mail e senha).
- CRUD de livros no Cloud Firestore, associado ao UID do usuário (`ownerId`).
- Cache local da última lista (`shared_preferences`), com aviso de dados desatualizados quando está offline.
- Busca de dados do livro no serviço Web Open Library, com tratamento de falhas.
- Foto da capa pela câmera (`image_picker`), com alternativa "salvar sem foto".
- Arquitetura MVVM: `View` (screens), `ViewModel`, `Repository` e `Service`.

## Versão avaliada
- Versão do app: 1.0.0+1
- Tag: `m2-final`
- Flutter 3.47.6, Dart 3.13.5
- Android de teste: moto g34 5G, Android 15 (API 35)

## Como reproduzir (clone limpo)
```bash
git clone https://github.com/Xnatani/minha_biblioteca.git
cd minha_biblioteca
git checkout m2-final
flutter pub get
dart format --output=none --set-exit-if-changed .
flutter analyze
flutter test
flutter run
```

O projeto usa o Firebase do autor (`lib/firebase_options.dart` e `android/app/google-services.json`).
Esses arquivos contêm apenas identificadores públicos do projeto; o acesso aos dados é controlado
pelas regras em `firestore.rules`, que isolam os documentos por usuário.

### Teste de integração (Android conectado)
Requer a conta de teste `e2e.teste@example.com` criada no Firebase Authentication.
```bash
flutter test integration_test/app_test.dart -d ID_DO_APARELHO
```

### Release (APK e AAB assinados)
A chave de upload e o arquivo `android/key.properties` não fazem parte do repositório
(são fornecidos por canal privado). Formato do `key.properties`:
```
storePassword=...
keyPassword=...
keyAlias=upload
storeFile=upload-keystore.jks
```
Com a chave em `android/app/upload-keystore.jks`:
```bash
flutter build apk --release
flutter build appbundle --release
```
Saídas:
- `build/app/outputs/flutter-apk/app-release.apk`
- `build/app/outputs/bundle/release/app-release.aab`

Sem o `key.properties`, o build de release usa a chave de debug (útil só para testes locais).

## Estrutura
```
lib/
  models/         livro.dart
  screens/        login_page, lista_page, detalhe_page, formulario_page
  viewmodels/     session_view_model, lista_view_model
  repositories/   livros_repository
  services/       auth_service, livros_remote_source, livros_local_source,
                  open_library_service, imagem_service
  widgets/        livro_card, estado_vazio
test/             testes de unidade e de widget
integration_test/ fluxo de integração (login, criar, remover, logout)
firestore.rules   regras de segurança
```

## Fontes e recursos externos
Flutter, Firebase (Auth e Firestore), Open Library API, e os pacotes declarados no `pubspec.yaml`
(`http`, `image_picker`, `path_provider`, `shared_preferences`).