# Modelo Atualizar Token Ou Bot

```text
Use a skill `dex-bootstrap-pai`.

Atualize o Dex Agent Pai existente para usar um novo BOT_TOKEN/bot Telegram.

Objetivo:
- manter `C:\CodexProjetos\dex-agent` atualizado;
- manter `%USERPROFILE%\.dex-agent` atualizado;
- pedir o novo BOT_TOKEN apenas no PowerShell seguro;
- validar o novo token por `getMe`;
- atualizar `TELEGRAM_EXPECTED_USERNAME`;
- preservar `ALLOWED_USER_IDS` e `PROACTIVE_USER_IDS` existentes no `.env`;
- nao tentar redescobrir ID se os IDs ja existirem;
- se eu quiser trocar tambem a pessoa autorizada, pedir `-AllowedUserIds` e
  `-ProactiveUserIds`.

Comando base:
powershell -ExecutionPolicy Bypass -File .\scripts\bootstrap-dex-agent-parent.ps1 -Start -RunTelegramLiveCheck

Regras:
- nunca pedir token na conversa;
- nunca imprimir token, `.env` ou URL com token;
- nao apagar webhook sem autorizacao explicita;
- no final, informar bot username novo, se os IDs foram preservados e quais
  checks passaram.
```
