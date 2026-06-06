---
name: dex-audio
description: Alias curto para audio do Dex Agent. Redireciona para a skill canonica dex-agent-audio-summary.
---

# Dex Audio Redirect

`dex-audio` e alias curto. A skill canonica e:

```text
dex-agent-audio-summary
```

Fonte viva preferida em instalacao operacional:

```text
$env:USERPROFILE\.dex-agent\skills\dex-agent-audio-summary\SKILL.md
```

Fonte do repo:

```text
<REPO>\skills\dex-agent-audio-summary\SKILL.md
```

Antes de agir:

1. Se existir a fonte operacional em `$env:USERPROFILE\.dex-agent`, leia ela primeiro.
2. Caso contrario, leia `<REPO>\skills\dex-agent-audio-summary\SKILL.md`.
3. Siga o contrato de `dex-agent-audio-summary`.
4. Nao use este alias como contrato completo.
5. Nao copie, exiba, registre ou exponha tokens, `.env`, Authorization headers
   ou URLs com segredo.
