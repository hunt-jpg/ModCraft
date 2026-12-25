# Como publicar o ModCraft

1. Crie um projeto grátis em supabase.com.
2. SQL Editor: cole o conteúdo de `supabase.sql` e clique em Run.
3. Crie uma chave em virustotal.com (perfil > API key).
4. Edge Functions > Deploy a new function > via editor. Nome: `verificar`. Cole `verificar.ts`.
   Em Secrets, crie `VT_KEY` com a chave do VirusTotal.
5. Publique o `index.html` (ex.: GitHub Pages) e copie o endereço.
6. No Google Cloud Console, crie um "OAuth client ID" do tipo Web. Em "Authorized redirect URI",
   use o endereço que o Supabase mostra em Authentication > Providers > Google.
   Cole o Client ID e o Secret nessa mesma tela do Supabase.
7. Authentication > URL Configuration: coloque o endereço do seu site em Site URL e Redirect URLs.
8. No `index.html`, preencha `SUPABASE_URL` e `SUPABASE_ANON_KEY` (Project Settings > API) e publique de novo.

Nunca coloque a chave `service_role` no index.html.
