# Modelo Informar ID Manual

```text
Use a skill `dex-bootstrap-pai`.

O Telegram nao permitiu descobrir `from.id` automaticamente por `getUpdates`.
Continue a instalacao usando ID manual.

Explique curto:
- o bot username pode ser descoberto pelo token via `getMe`;
- o ID do usuario so aparece se houver update recente ou se o usuario informar;
- se nao houver update, o Telegram nao fornece esse ID apenas pelo token.

Peca somente o necessario:
- `AllowedUserIds`: ID Telegram da pessoa autorizada;
- opcionalmente `ProactiveUserIds`, se for diferente.

Comando:
powershell -ExecutionPolicy Bypass -File .\scripts\bootstrap-dex-agent-parent.ps1 `
  -AllowedUserIds "<from_id>" `
  -ProactiveUserIds "<from_id>" `
  -Start `
  -RunTelegramLiveCheck

Nunca pedir token na conversa. O token continua sendo digitado apenas no
PowerShell seguro.
```
