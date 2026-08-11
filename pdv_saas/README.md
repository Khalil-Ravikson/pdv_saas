# pdv_saas

A new Flutter project.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Learn Flutter](https://docs.flutter.dev/get-started/learn-flutter)
- [Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Flutter learning resources](https://docs.flutter.dev/reference/learning-resources)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.

## Configuração de ambiente

O app lê a URL e a chave do Supabase em tempo de compilação, via
`--dart-define-from-file`. Nenhum segredo fica hardcoded no código.

1. Copie `config/env.example.json` para `config/env.local.json` (já
   gitignored) e preencha com as credenciais do seu projeto Supabase
   (Project Settings → API — nunca use a `service_role` key aqui).
2. Rode o app:

   ```bash
   flutter run --dart-define-from-file=config/env.local.json
   ```

`flutter analyze` e `flutter test` não precisam do `--dart-define-from-file`
— os testes usam um `AuthRepository` fake, sem tocar no Supabase real.

## Supabase CLI local

O CLI do Supabase é usado via `npx` (dependência de desenvolvimento em
`package.json`, não faz parte do app):

```bash
npm install
npx supabase init      # já feito neste repositório
npx supabase start     # sobe Postgres/Auth local via Docker (opcional)
npx supabase migration new <nome>   # ao criar a primeira migration
```
