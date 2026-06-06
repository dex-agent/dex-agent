---
name: dex-bootstrap-pai
description: Use quando for instalar ou atualizar o Dex Agent pai em uma nova maquina Windows a partir do token do Bot API Telegram, preparando C:\CodexProjetos\dex-agent e %USERPROFILE%\.dex-agent sem expor segredos.
---

# Dex Bootstrap Pai

Use esta skill para preparar uma maquina nova com o Dex Agent pai operacional.

Foco de produto: a pessoa deve conseguir instalar com minimo conhecimento e sem
repetir acoes desnecessarias. A rota principal deve ser um prompt unico para
Codex executar a instalacao guiada. O modo mais seguro pede o token somente
quando o PowerShell pedir; o modo de menor atrito aceita token, botname e ID no
proprio prompt do usuario, tratando o token como segredo ja exposto no chat e
usando arquivo temporario local apagado ao final.

## Contrato

- Repositorio oficial: `https://github.com/dex-agent/dex-agent.git`.
- Script bootstrap oficial:
  `https://raw.githubusercontent.com/dex-agent/dex-agent/main/scripts/bootstrap-dex-agent-parent.ps1`.
- Clone de desenvolvimento: `C:\CodexProjetos\dex-agent`.
- Instalacao operacional do pai: `$env:USERPROFILE\.dex-agent`.
- Caminho canônico de instalacao hoje: GitHub/raw script. Em 2026-06-06,
  `npm view dex-agent` retornou 404 e o pacote local nao declara `bin`; portanto
  nao usar nem prometer `npx dex-agent` como instalador ate existir pacote
  publicado com binario verificavel.
- O token do Telegram nunca entra em prompt, commit, docs, resposta final ou
  historico de shell.
- O script deve pedir `BOT_TOKEN` por `Read-Host -AsSecureString`, ou receber
  `-BotTokenPath` somente quando o operador autorizar um arquivo temporario
  local.
- Quando o usuario fornecer token no chat por escolha explicita, nao discutir
  seguranca antes de agir: reconhecer que e o modo de menor atrito, nao repetir
  o token, salvar em arquivo temporario fora do repo, chamar o script com
  `-BotTokenPath`, apagar o temporario em bloco `finally`, e recomendar rotacao
  se o chat nao for privado/confiavel.
- `getMe` descobre `TELEGRAM_EXPECTED_USERNAME`.
- `-ExpectedBotUsername` deve ser usado quando o usuario informar botname; se o
  `getMe` retornar outro username, parar sem gravar configuracao.
- `getUpdates` deve tentar descobrir `ALLOWED_USER_IDS` primeiro, sem pedir nada
  ao usuario, usando updates recentes da fila. A primeira tentativa deve ser nao
  destrutiva, sem `offset` negativo. So usar offset negativo com autorizacao
  explicita (`-AllowForgetOldUpdatesForDiscovery`), porque o Telegram pode
  esquecer updates anteriores da fila.
- So sugerir `/start` se nao houver update recente que identifique o usuario.
- `ALLOWED_USER_IDS` controla quem pode conversar; `PROACTIVE_USER_IDS` controla
  avisos admin/proativos. Na duvida, usar o mesmo ID do dono para ambos.
- Em atualizacao de Dex Pai existente, se `ALLOWED_USER_IDS` e
  `PROACTIVE_USER_IDS` ja existirem no `.env`, preservar esses valores ao trocar
  token/bot. Para trocar a pessoa autorizada, o operador deve informar
  `-AllowedUserIds` e, se necessario, `-ProactiveUserIds`.
- O pai nasce com `CODEX_BACKEND=sdk`, workdir `%USERPROFILE%/.dex-agent` e
  `FINAL_ACTIONS_AUTO_OFFER=false`.
- A skill deve validar que o `.env` ficou presetado antes de declarar pronto:
  bot, usuario permitido, destino proativo, workdir, SDK, rede liberada e painel
  final automatico desligado.
- Lente `focado`: antes de pedir qualquer acao humana, perguntar se o script
  consegue fazer sozinho com seguranca. A pessoa so deve agir quando o dado nao
  puder ser descoberto automaticamente.

## Modo Dados No Chat

Use este modo quando o usuario quiser maxima simplicidade e fornecer no prompt:

- `BOT_TOKEN`;
- bot username esperado;
- `ALLOWED_USER_IDS`;
- opcionalmente `PROACTIVE_USER_IDS`.

Neste modo, o prompt do usuario deve conter apenas os dados. A skill ja deve
saber o resto:

1. Tratar o token como segredo sensivel ja fornecido pelo usuario.
2. Nao repetir, imprimir, registrar, responder, commitar ou colocar o token em
   argumento de linha de comando.
3. Gravar o token em arquivo temporario local fora do repo, chamar o script com
   `-BotTokenPath` e apagar o temporario em `finally`.
4. Usar `-ExpectedBotUsername`; se o `getMe` retornar outro username, parar sem
   gravar configuracao nem iniciar o bot.
5. Usar `-AllowedUserIds` e `-ProactiveUserIds` informados; nao tentar descobrir
   ID por `getUpdates`.
6. Criar ou atualizar `C:\CodexProjetos\dex-agent`.
7. Criar ou atualizar `%USERPROFILE%\.dex-agent`.
8. Rodar `npm install`, `npm run healthcheck`, `npm run env:check` e check
   Telegram real quando possivel.
9. Nao apagar webhook nem usar offset negativo sem autorizacao explicita.
10. Finalizar sem segredo, informando apenas caminhos, bot username validado,
    IDs configurados, checks e status.

## Fluxo

## Fontes De Instalacao

A skill deve saber os caminhos sem depender do prompt externo:

1. Se o repo ja existir localmente, usar
   `C:\CodexProjetos\dex-agent\scripts\bootstrap-dex-agent-parent.ps1`.
2. Se o repo nao existir, baixar o script raw oficial para `$env:TEMP` e rodar
   esse script. O script cria/atualiza o clone de desenvolvimento e o Dex Pai.
3. Depois que o repo existir, comandos locais podem usar:
   `npm run dex:bootstrap-parent`.
4. Nao usar `npx dex-agent` enquanto `npm view dex-agent` nao retornar pacote
   publicado com campo `bin` adequado.

Comando raw canônico para agente executar quando precisar baixar o instalador:

```powershell
$scriptPath = Join-Path $env:TEMP "bootstrap-dex-agent-parent.ps1"
Invoke-WebRequest "https://raw.githubusercontent.com/dex-agent/dex-agent/main/scripts/bootstrap-dex-agent-parent.ps1" -OutFile $scriptPath
powershell -ExecutionPolicy Bypass -File $scriptPath
```

## Prompt Unico Para Usuario Leigo

Este e o prompt principal que qualquer usuario deve copiar e colar em uma
conversa Codex na maquina nova:

```text
Instale o Dex Agent pai nesta maquina Windows com o menor numero de passos.

Use a skill `dex-bootstrap-pai` se estiver disponivel. Se a skill ainda nao
estiver instalada, use este contrato diretamente.

Objetivo:
- criar ou atualizar `C:\CodexProjetos\dex-agent`;
 - criar ou atualizar `%USERPROFILE%\.dex-agent`;
 - configurar o `.env` do Dex Pai a partir do token do meu Bot API Telegram;
 - descobrir o username do bot automaticamente via `getMe`;
 - descobrir meu ID permitido lendo `getUpdates` automaticamente; se eu ja falei
  com o bot recentemente, nao pedir para repetir `/start`; sugerir `/start`
  somente se nao houver update recente; pedir o ID manual somente se isso
  falhar;
- deixar o Dex Pai pronto para iniciar com backend SDK.

Regras:
- nao me peca para colar o token na conversa;
- rode um comando/script que peca `BOT_TOKEN` no PowerShell com entrada segura;
- nunca imprima, registre, responda ou salve o token fora do `.env` local;
- se `getUpdates` nao puder descobrir meu ID, pare e me diga exatamente como
  reenviar com `-AllowedUserIds`;
- nao descarte updates antigos com offset negativo sem autorizacao explicita;
- nao registrar autostart por padrao;
- no final, responder sem token.

Comando preferido:
Baixe e rode `scripts/bootstrap-dex-agent-parent.ps1` do repo oficial, ou use a
copia local se o repo ja existir. Rode com `-Start -RunTelegramLiveCheck`.

Antes de declarar pronto, valide que o `.env` ficou presetado com:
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

Checks obrigatorios:
- `npm install`;
- `npm run healthcheck`;
- `npm run env:check`;
- check Telegram real quando o token estiver configurado.

Formato final:
- caminho do clone de desenvolvimento;
- caminho do Dex Pai operacional;
- bot username descoberto;
- como o ID permitido foi obtido;
- checks executados;
- comando de start/status;
- nenhuma informacao sensivel.
```

Rota manual simples para maquina nova, se a pessoa nao estiver usando Codex:

1. Abrir PowerShell.
2. Colar o comando unico abaixo.
3. Quando aparecer `BOT_TOKEN`, colar o token do BotFather.
4. Se o script pedir, abrir o Telegram e enviar `/start` para o bot.
5. Aguardar os checks.

Comando unico:

```powershell
Set-ExecutionPolicy -Scope Process Bypass -Force; $scriptPath = Join-Path $env:TEMP "bootstrap-dex-agent-parent.ps1"; Invoke-WebRequest "https://raw.githubusercontent.com/dex-agent/dex-agent/main/scripts/bootstrap-dex-agent-parent.ps1" -OutFile $scriptPath; powershell -ExecutionPolicy Bypass -File $scriptPath -Start -RunTelegramLiveCheck
```

Fluxo interno do script:

1. Confirmar que Git, Node e npm existem no PATH.
2. Criar ou atualizar `C:\CodexProjetos\dex-agent`.
3. Criar ou atualizar `$env:USERPROFILE\.dex-agent`.
4. Pedir o token por prompt seguro.
5. Validar o bot com `getMe`.
6. Descobrir `ALLOWED_USER_IDS` por `getUpdates` usando updates recentes. A
   tentativa padrao nao deve usar offset negativo; pedir `/start` apenas se
   ainda nao houver update que identifique o usuario; ou receber
   `-AllowedUserIds`.
7. Escrever `.env` local do pai sem imprimir token.
8. Rodar `npm install`, `npm run healthcheck` e `npm run env:check`.
9. Opcionalmente rodar check Telegram real e iniciar o bot escondido.
10. Responder com caminhos, bot username e status, sem token.

## Comando Base

Se o repo ja existe localmente:

```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\bootstrap-dex-agent-parent.ps1 `
  -Start `
  -RunTelegramLiveCheck
```

Para trocar apenas o bot/token do Dex Pai existente, rode o mesmo comando. O
script deve validar o novo token por `getMe`, atualizar
`TELEGRAM_EXPECTED_USERNAME` e preservar os IDs existentes no `.env` quando eles
ja existirem. Se a troca tambem for de pessoa autorizada, use:

```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\bootstrap-dex-agent-parent.ps1 `
  -AllowedUserIds "<novo_from_id>" `
  -ProactiveUserIds "<novo_from_id>" `
  -Start `
  -RunTelegramLiveCheck
```

Ou dê duplo clique em:

```text
scripts\install-dex-agent-parent.cmd
```

Se `getUpdates` nao achar seu usuario:

```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\bootstrap-dex-agent-parent.ps1 `
  -AllowedUserIds "<seu_from_id>" `
  -ProactiveUserIds "<seu_from_id>" `
  -Start
```

## Prompt Pronto

Use os modelos internos em `skills/dex-bootstrap-pai/templates/` como repertorio
da propria skill. O usuario final nao deve precisar saber o nome do modelo,
template ou rota interna. A skill deve escolher o menor modelo suficiente para o
caso:

- `minimo-usuario.md`: prompt curto para nova janela/contexto, quando o operador
  so quer instalar ou atualizar com minimo atrito.
- `instalar-dados-no-chat.md`: instalacao mais simples para usuario leigo que
  cola token, botname e ID permitido no prompt e quer que o agente resolva; este
  modelo deve conter so os dados, porque a skill ja conhece as regras.
- `bootstrap-prompt.md`: contrato completo de instalacao/atualizacao, para
  agentes que precisam de todos os detalhes.
- `instalar-maquina-nova.md`: instalacao do zero em maquina Windows nova.
- `atualizar-token-bot.md`: troca de token/bot em Dex Pai ja existente,
  preservando IDs do `.env`.
- `informar-id-manual.md`: fallback quando Telegram nao permite descobrir
  `from.id` por `getUpdates`.
- `diagnostico-getme-falhou.md`: troubleshooting quando `getMe` retorna erro.

Regra de escolha interna:

1. Se o usuario pedir "um prompt so" ou abrir nova janela, usar
   `minimo-usuario.md`.
2. Se o usuario fornecer token, botname e ID no chat, usar
   `instalar-dados-no-chat.md`.
3. Se for maquina nova sem dados no chat, usar `instalar-maquina-nova.md`.
4. Se for trocar bot/token em instalacao existente, usar
   `atualizar-token-bot.md`.
5. Se o problema for ID nao encontrado, usar `informar-id-manual.md`.
6. Se o token nao validar no Telegram, usar `diagnostico-getme-falhou.md`.
7. Se houver duvida entre cenarios, usar `bootstrap-prompt.md`.

## Nao Fazer

- Nao aceitar `-BotToken` em linha de comando.
- Nao imprimir `.env`, token ou URL completa contendo token.
- Nao chamar `deleteWebhook` para usar `getUpdates` sem autorizacao explicita
  `-AllowWebhookDeleteForUpdates`.
- Nao usar `offset` negativo em `getUpdates` sem autorizacao explicita
  `-AllowForgetOldUpdatesForDiscovery`.
- Nao registrar autostart por padrao.
- Nao tratar `chat.id` de grupo como `ALLOWED_USER_IDS`; a autorizacao do bot
  usa `from.id`.

## Repertorio Oficial Telegram

- Bot API `getMe`: valida o token e retorna um objeto `User` do bot.
- Bot API `getUpdates`: recebe updates por long polling; updates ficam no
  servidor ate serem recebidos, mas no maximo por 24 horas.
- `getUpdates` e webhook sao mutuamente exclusivos; se webhook estiver ativo,
  usar `getWebhookInfo`/`deleteWebhook` somente com permissao explicita.
- `allowed_updates` e uma lista JSON serializada.
- O campo correto para autorizar pessoa e `message.from.id` ou
  `callback_query.from.id`; `chat.id` pode representar grupo ou canal.
- `/start` inicia a interacao com o usuario; nao precisa ser pedido de novo se
  ja existir update recente suficiente para descobrir `from.id`.
