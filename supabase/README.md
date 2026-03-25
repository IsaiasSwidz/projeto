# Supabase Setup

Arquivos deste diretório servem como base de integração com Supabase.

## Serviços usados

- Supabase Auth com e-mail e senha
- Tabela `inventory_items` no Postgres
- Políticas RLS para isolar dados por usuário

## Variáveis esperadas

- `SUPABASE_URL`
- `SUPABASE_ANON_KEY`

## Deploy

Para usar o workflow com deploy, configure os secrets necessários do provedor onde o app Flutter Web será hospedado.
