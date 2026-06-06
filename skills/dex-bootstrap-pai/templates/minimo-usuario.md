# Modelo Minimo Para Nova Janela

```text
Use a skill `dex-bootstrap-pai`.

Instale ou atualize o Dex Agent Pai nesta maquina Windows com o menor esforco
possivel.

Regras:
- nao peca o BOT_TOKEN na conversa;
- peca o BOT_TOKEN apenas no PowerShell seguro;
- crie ou atualize `C:\CodexProjetos\dex-agent`;
- crie ou atualize `%USERPROFILE%\.dex-agent`;
- descubra o bot username por `getMe`;
- se ja existir `.env`, preserve `ALLOWED_USER_IDS` e `PROACTIVE_USER_IDS`;
- se for instalacao nova, tente descobrir meu `from.id` por `getUpdates`;
- so peca `/start` ou `-AllowedUserIds` se o Telegram nao permitir descobrir
  sozinho;
- nao apague webhook nem use offset negativo sem minha autorizacao;
- nunca imprima token, `.env` ou URL com token.

Rode o instalador e valide:
- `npm run healthcheck`;
- `npm run env:check`;
- check Telegram real quando possivel.

No final, diga apenas:
- caminho do clone de desenvolvimento;
- caminho do Dex Pai operacional;
- bot username descoberto;
- como os IDs foram obtidos ou preservados;
- checks executados;
- status final sem nenhum segredo.
```
