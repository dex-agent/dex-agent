# Modelos Dex Bootstrap Pai

Estes modelos sao repertorio interno da skill `dex-bootstrap-pai`. Eles existem
para que uma nova janela de contexto nao dependa de um prompt externo grande.
O usuario final nao deve precisar saber o nome destes arquivos; basta acionar a
skill e fornecer os dados.

## Como Escolher

- `minimo-usuario.md`: use quando o operador quer apenas copiar um prompt curto
  e deixar o agente decidir o caminho.
- `instalar-dados-no-chat.md`: use quando o operador quer maxima simplicidade e
  vai informar token, botname e ID no proprio chat.
- `bootstrap-prompt.md`: use quando o agente precisa do contrato completo.
- `instalar-maquina-nova.md`: use para instalar em Windows novo.
- `atualizar-token-bot.md`: use para trocar o bot/token do Dex Pai existente.
- `informar-id-manual.md`: use quando `getUpdates` nao descobriu o usuario.
- `diagnostico-getme-falhou.md`: use quando o token nao valida no `getMe`.

## Regras Fixas

- Repositorio oficial: `https://github.com/dex-agent/dex-agent.git`.
- Script raw oficial:
  `https://raw.githubusercontent.com/dex-agent/dex-agent/main/scripts/bootstrap-dex-agent-parent.ps1`.
- Rota canonica atual: GitHub/raw script. Nao usar `npx dex-agent` ate existir
  pacote npm publicado com `bin` verificavel.
- Nunca pedir token na conversa.
- Pedir token somente no PowerShell seguro.
- Nunca imprimir token, `.env` ou URL com token.
- Excecao de menor atrito: se o usuario ja forneceu token no chat por escolha
  explicita, nao repetir o token; mover para arquivo temporario local, usar
  `-BotTokenPath`, apagar o temporario e nao registrar o valor em logs/docs.
- Preservar IDs existentes no `.env` ao trocar apenas token/bot.
- Nao apagar webhook nem usar offset negativo sem autorizacao explicita.
- Finalizar com caminhos, bot username, origem dos IDs, checks e status.
