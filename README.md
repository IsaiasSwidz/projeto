# Inventory App

Aplicação web de inventário criada em Flutter com estrutura organizada para:

- autenticação de usuários
- CRUD de itens de inventário
- separação por usuário
- UI responsiva
- preparação para integração com Supabase

## Estrutura

```text
lib/
  app/
  core/
  features/
    auth/
    inventory/
  integrations/
    supabase/
supabase/
.github/workflows/
```

## Como rodar

```bash
flutter pub get
flutter run -d chrome
```

## Estado atual

O projeto usa serviços locais em memória para permitir desenvolvimento imediato sem depender de credenciais externas. A troca para Supabase pode ser feita substituindo:

- `FakeAuthService` por `SupabaseAuthService`
- `InMemoryInventoryRepository` por `SupabaseInventoryRepository`

Os stubs de integração já existem em:

- `lib/integrations/supabase/supabase_auth_service.dart`
- `lib/integrations/supabase/supabase_inventory_repository.dart`

## Próximos passos para Supabase

1. Criar projeto no Supabase.
2. Habilitar Auth com e-mail e senha.
3. Executar o script [supabase/schema.sql](c:\Users\Isaias_Swidzinski.EDU_FIESC\Documents\GitHub\Novo-projeto-aleatorio-do-prof-de-terca\projeto\supabase\schema.sql).
4. Adicionar `supabase_flutter` ao projeto.
5. Inicializar o cliente com `SUPABASE_URL` e `SUPABASE_ANON_KEY`.
6. Trocar os serviços locais pelos adaptadores Supabase.

## CI/CD

Há um workflow base em [.github/workflows/flutter_web.yml](c:\Users\Isaias_Swidzinski.EDU_FIESC\Documents\GitHub\Novo-projeto-aleatorio-do-prof-de-terca\projeto\.github\workflows\flutter_web.yml) com build para `dev` e `main`. O deploy pode apontar para Vercel, Netlify ou outro host para Flutter Web.
