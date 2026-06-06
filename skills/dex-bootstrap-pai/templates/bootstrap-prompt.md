# Prompt De Bootstrap Do Dex Pai

```text
Use `skills/dex-bootstrap-pai/SKILL.md`.

Objetivo:
Instalar ou atualizar o Dex Agent pai em uma maquina Windows nova, com uma
experiencia de menor esforco para usuario leigo: um prompt, token digitado no
PowerShell seguro, descoberta automatica do usuario permitido sempre que
possivel e checks finais.

Ambiente padrao:
- Clone de desenvolvimento: C:\CodexProjetos\dex-agent
- Dex Pai operacional: %USERPROFILE%\.dex-agent
- Repositorio: https://github.com/dex-agent/dex-agent.git

O que eu vou fornecer:
- Apenas o BOT_TOKEN, digitado no prompt seguro do PowerShell quando o script
  pedir. Nao pedir para eu colar o token na conversa.

Rota de menor esforco:

1. Peça para eu abrir PowerShell.
2. Peça para eu colar este comando unico:

   Set-ExecutionPolicy -Scope Process Bypass -Force; $scriptPath = Join-Path $env:TEMP "bootstrap-dex-agent-parent.ps1"; Invoke-WebRequest "https://raw.githubusercontent.com/dex-agent/dex-agent/main/scripts/bootstrap-dex-agent-parent.ps1" -OutFile $scriptPath; powershell -ExecutionPolicy Bypass -File $scriptPath -Start -RunTelegramLiveCheck

3. Quando o PowerShell pedir `BOT_TOKEN`, eu colo o token ali, nao na conversa.
4. O script deve tentar descobrir meu ID sozinho primeiro usando updates
   recentes, sem descartar updates antigos por padrao.
5. Se eu ja falei com o bot recentemente, nao pedir para eu fazer `/start` de
   novo.
6. So quando nao houver update recente que identifique o usuario, sugerir que eu
   envie `/start` ao bot no Telegram.
7. Se `getUpdates` nao descobrir meu ID, pare e me diga o comando com
   `-AllowedUserIds`, sem pedir o token na conversa. So use
   `-AllowForgetOldUpdatesForDiscovery` se eu autorizar descartar updates
   antigos da fila.

Tarefas:
1. Confirmar Git, Node e npm no PATH.
2. Criar ou atualizar `C:\CodexProjetos\dex-agent`.
3. Criar ou atualizar `%USERPROFILE%\.dex-agent`.
4. Rodar o script:

   powershell -ExecutionPolicy Bypass -File .\scripts\bootstrap-dex-agent-parent.ps1 -Start -RunTelegramLiveCheck

5. Quando o script pedir `BOT_TOKEN`, aguardar eu digitar no prompt seguro.
6. Usar `getMe` para descobrir o username do bot.
7. Se `ALLOWED_USER_IDS` nao foi informado, usar `getUpdates` com updates
   recentes para descobrir meu `from.id` sem pedir acao humana primeiro. A
   primeira tentativa nao deve usar offset negativo. Em atualizacao de Dex Pai
   existente, se `ALLOWED_USER_IDS` ja existir no `.env`, preservar o ID atual
   e nao obrigar nova descoberta.
8. Se `getUpdates` nao retornar usuario, parar e pedir `-AllowedUserIds`
   explicitamente.
9. Escrever `.env` somente no Dex Pai local.
10. Validar que o `.env` ficou presetado para Dex Pai:
    - `BOT_TOKEN` preenchido;
    - `TELEGRAM_EXPECTED_USERNAME` descoberto;
    - `TELEGRAM_SMOKE_CHAT_ID` preenchido;
    - `ALLOWED_USER_IDS` preenchido;
    - `PROACTIVE_USER_IDS` preenchido;
    - `WORKSPACE_ROOT=%USERPROFILE%/.dex-agent`;
    - `CODEX_WORKDIR=%USERPROFILE%/.dex-agent`;
    - `GITHUB_DEFAULT_WORKDIR=%USERPROFILE%/.dex-agent`;
    - `CODEX_BACKEND=sdk`;
    - `CODEX_SDK_SANDBOX_MODE=danger-full-access`;
    - `CODEX_SDK_APPROVAL_POLICY=never`;
    - `CODEX_SDK_NETWORK_ACCESS_ENABLED=true`;
    - `FINAL_ACTIONS_AUTO_OFFER=false`.
11. Rodar `npm install`, `npm run healthcheck`, `npm run env:check` e check
    Telegram quando configurado.
12. Se `-Start` foi usado, confirmar status local do processo.

Regras de seguranca:
- Nunca imprimir, repetir, registrar ou salvar o BOT_TOKEN fora do `.env` local.
- Nunca colocar token em docs, commit, prompt, resposta final, screenshot ou log.
- Nao usar `-BotToken` em argumento de shell.
- Nao apagar webhook sem autorizacao explicita.
- Nao usar offset negativo em `getUpdates` sem autorizacao explicita.
- Nao registrar autostart por padrao.

Formato final:
- Caminho do clone de desenvolvimento.
- Caminho do Dex Pai operacional.
- Bot username descoberto.
- Se IDs foram descobertos por getUpdates ou informados manualmente.
- Se IDs foram preservados do `.env` existente durante troca de bot/token.
- Checks executados e resultado.
- Como iniciar/parar/status depois.
- Nenhum token ou valor sensivel.
```
