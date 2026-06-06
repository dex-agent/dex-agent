# Modelo Diagnostico getMe Falhou

```text
Use a skill `dex-bootstrap-pai`.

O Telegram `getMe` falhou ao validar o BOT_TOKEN.

Diagnostico provavel:
- token incorreto;
- token revogado;
- token copiado incompleto;
- caractere extra ao copiar;
- token exposto e regenerado no BotFather.

Orientacao:
1. nao repetir nem imprimir o token;
2. tratar token colado em conversa como exposto;
3. pedir para gerar/copiar um novo token no BotFather;
4. rerodar o instalador;
5. se o erro persistir, registrar apenas codigo/descricao sanitizada, nunca a
   URL completa ou o token.

Mensagem para usuario leigo:
"O token nao validou no Telegram. Gere ou copie novamente no BotFather e rode o
instalador outra vez. Nao cole o token na conversa; digite apenas no prompt
seguro do PowerShell."
```
