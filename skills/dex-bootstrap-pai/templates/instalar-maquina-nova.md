# Modelo Instalar Em Maquina Nova

```text
Use a skill `dex-bootstrap-pai`.

Instale o Dex Agent Pai do zero nesta maquina Windows.

Ambiente esperado:
- clone de desenvolvimento: `C:\CodexProjetos\dex-agent`;
- instalacao operacional: `%USERPROFILE%\.dex-agent`;
- repositorio: `https://github.com/dex-agent/dex-agent.git`.

Execute o caminho de menor esforco:
1. confirme Git, Node e npm no PATH;
2. baixe ou atualize o repo oficial;
3. rode `scripts/bootstrap-dex-agent-parent.ps1 -Start -RunTelegramLiveCheck`;
4. peca o BOT_TOKEN apenas no prompt seguro do PowerShell;
5. descubra o bot username por `getMe`;
6. tente descobrir `ALLOWED_USER_IDS` por `getUpdates` sem offset negativo;
7. se nao houver update recente, peca `/start` uma unica vez;
8. se ainda falhar, peca `-AllowedUserIds`;
9. grave `.env` somente localmente em `%USERPROFILE%\.dex-agent`;
10. rode `npm install`, `npm run healthcheck`, `npm run env:check` e check
    Telegram real quando possivel.

Nao imprimir token, `.env`, URL com token ou dados sensiveis.
```
