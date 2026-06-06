# Modelos Dex Bootstrap Pai

Estes modelos sao prompts internos da skill `dex-bootstrap-pai`. Eles existem
para que uma nova janela de contexto nao dependa de um prompt externo grande.

## Como Escolher

- `minimo-usuario.md`: use quando o operador quer apenas copiar um prompt curto
  e deixar o agente decidir o caminho.
- `bootstrap-prompt.md`: use quando o agente precisa do contrato completo.
- `instalar-maquina-nova.md`: use para instalar em Windows novo.
- `atualizar-token-bot.md`: use para trocar o bot/token do Dex Pai existente.
- `informar-id-manual.md`: use quando `getUpdates` nao descobriu o usuario.
- `diagnostico-getme-falhou.md`: use quando o token nao valida no `getMe`.

## Regras Fixas

- Nunca pedir token na conversa.
- Pedir token somente no PowerShell seguro.
- Nunca imprimir token, `.env` ou URL com token.
- Preservar IDs existentes no `.env` ao trocar apenas token/bot.
- Nao apagar webhook nem usar offset negativo sem autorizacao explicita.
- Finalizar com caminhos, bot username, origem dos IDs, checks e status.
