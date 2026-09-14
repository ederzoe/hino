# Hinos

Aplicativo Flutter para consulta, leitura e compartilhamento de hinos.

## Fontes de dados

- Android, iOS, macOS e Windows usam `assets/db/hinos.db`.
- A versão Web usa `assets/db/hinos.json`, sem SQLite ou WebAssembly.

Depois de alterar o banco SQLite, atualize o arquivo Web:

```powershell
python tools/export_hinos_web.py
```

## Publicação Web

Para publicar na raiz de um domínio:

```powershell
flutter build web --release
```

Para publicar em uma subpasta, por exemplo `https://exemplo.com/hinos/`:

```powershell
flutter build web --release --base-href /hinos/
```

Envie todo o conteúdo da pasta `build/web` para a pasta pública do servidor.
Não é necessário PHP nem banco de dados no servidor; os arquivos podem ser
servidos diretamente pelo Apache, Nginx ou outro servidor HTTP.
