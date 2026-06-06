param(
  [string]$RepoUrl = "https://github.com/dex-agent/dex-agent.git",
  [string]$DevCloneRoot = "C:\CodexProjetos\dex-agent",
  [string]$DexAgentHome = (Join-Path $env:USERPROFILE ".dex-agent"),
  [string]$BotTokenPath = "",
  [string]$ExpectedBotUsername = "",
  [string]$AllowedUserIds = "",
  [string]$ProactiveUserIds = "",
  [switch]$SkipDevClone,
  [switch]$SkipParentUpdate,
  [switch]$AllowWebhookDeleteForUpdates,
  [switch]$AllowForgetOldUpdatesForDiscovery,
  [switch]$RunTelegramLiveCheck,
  [switch]$RunTelegramSmoke,
  [switch]$Start,
  [switch]$DryRun
)

$ErrorActionPreference = "Stop"

trap {
  Write-Output ""
  Write-Output "[ERRO] $($_.Exception.Message)"
  exit 1
}

function Write-Step {
  param(
    [string]$Number,
    [string]$Message
  )

  Write-Output ""
  Write-Output "[$Number] $Message"
}

function Assert-Command {
  param([string]$Name)

  if (-not (Get-Command $Name -ErrorAction SilentlyContinue)) {
    throw "Comando obrigatorio nao encontrado no PATH: $Name"
  }
}

function Get-PlainTextSecret {
  param([securestring]$Secret)

  $bstr = [Runtime.InteropServices.Marshal]::SecureStringToBSTR($Secret)
  try {
    return [Runtime.InteropServices.Marshal]::PtrToStringBSTR($bstr)
  } finally {
    [Runtime.InteropServices.Marshal]::ZeroFreeBSTR($bstr)
  }
}

function Get-BotToken {
  if (-not [string]::IsNullOrWhiteSpace($BotTokenPath)) {
    if (-not (Test-Path -LiteralPath $BotTokenPath)) {
      throw "BotTokenPath nao encontrado: $BotTokenPath"
    }
    return (Get-Content -LiteralPath $BotTokenPath -Raw).Trim()
  }

  Write-Output "Cole o token do BotFather na pergunta abaixo. O PowerShell nao mostra o token enquanto voce digita."
  $secureToken = Read-Host -Prompt "BOT_TOKEN" -AsSecureString
  $tokenText = Get-PlainTextSecret -Secret $secureToken
  if ([string]::IsNullOrWhiteSpace($tokenText)) {
    throw "BOT_TOKEN vazio."
  }
  return $tokenText.Trim()
}

function Invoke-TelegramApi {
  param(
    [string]$Token,
    [string]$Method,
    [hashtable]$Query = @{}
  )

  $builder = [System.UriBuilder]::new("https://api.telegram.org/bot$Token/$Method")
  if ($Query.Count -gt 0) {
    $pairs = foreach ($entry in $Query.GetEnumerator()) {
      [System.Uri]::EscapeDataString([string]$entry.Key) + "=" + [System.Uri]::EscapeDataString([string]$entry.Value)
    }
    $builder.Query = ($pairs -join "&")
  }
  return Invoke-RestMethod -Method Get -Uri $builder.Uri.AbsoluteUri -TimeoutSec 30
}

function Invoke-GitCloneOrUpdate {
  param(
    [string]$TargetPath,
    [string]$RemoteUrl,
    [string]$Label
  )

  $resolvedTarget = [System.IO.Path]::GetFullPath($TargetPath)
  $parentPath = Split-Path -Parent $resolvedTarget
  if ($parentPath) {
    New-Item -ItemType Directory -Force -Path $parentPath | Out-Null
  }

  if (-not (Test-Path -LiteralPath $resolvedTarget)) {
    if ($DryRun) {
      Write-Output "[DRY-RUN] git clone $RemoteUrl $resolvedTarget"
      return
    }
    git clone $RemoteUrl $resolvedTarget
    return
  }

  if (-not (Test-Path -LiteralPath (Join-Path $resolvedTarget ".git"))) {
    throw "$Label existe, mas nao parece ser um repositorio Git: $resolvedTarget"
  }

  $status = git -C $resolvedTarget status --porcelain
  git -C $resolvedTarget fetch --prune
  if (-not [string]::IsNullOrWhiteSpace(($status -join "`n"))) {
    Write-Warning "$Label tem alteracoes locais; fetch executado, pull --ff-only ignorado: $resolvedTarget"
    return
  }

  if ($DryRun) {
    Write-Output "[DRY-RUN] git -C $resolvedTarget pull --ff-only"
    return
  }
  git -C $resolvedTarget pull --ff-only
}

function Set-OrAppendEnvValue {
  param(
    [string]$Content,
    [string]$Name,
    [string]$Value
  )

  $line = "$Name=$Value"
  if ($Content -match "(?m)^$([regex]::Escape($Name))\s*=") {
    return [regex]::Replace($Content, "(?m)^$([regex]::Escape($Name))\s*=.*$", $line)
  }
  if ([string]::IsNullOrWhiteSpace($Content)) {
    return "$line`r`n"
  }
  return $Content.TrimEnd() + "`r`n$line`r`n"
}

function Get-DotEnvValue {
  param(
    [string]$Path,
    [string]$Name
  )

  if (-not (Test-Path -LiteralPath $Path)) {
    return ""
  }

  foreach ($line in Get-Content -LiteralPath $Path) {
    if ($line -match "^\s*$([regex]::Escape($Name))\s*=\s*(.*)\s*$") {
      $value = $Matches[1].Trim()
      if (($value.StartsWith('"') -and $value.EndsWith('"')) -or ($value.StartsWith("'") -and $value.EndsWith("'"))) {
        return $value.Substring(1, $value.Length - 2)
      }
      return $value
    }
  }

  return ""
}

function Assert-ParentEnvPreset {
  param(
    [string]$InstallRoot,
    [string]$ExpectedBotUsername,
    [string]$ExpectedAllowedIds,
    [string]$ExpectedProactiveIds
  )

  $envPath = Join-Path $InstallRoot ".env"
  $expectedInstallRoot = "%USERPROFILE%/.dex-agent"
  $checks = @(
    @{ Name = "BOT_TOKEN"; Expected = "<secret>"; RequiredNonEmpty = $true; Secret = $true },
    @{ Name = "TELEGRAM_EXPECTED_USERNAME"; Expected = $ExpectedBotUsername },
    @{ Name = "TELEGRAM_SMOKE_CHAT_ID"; Expected = (@($ExpectedAllowedIds -split "," | ForEach-Object { $_.Trim() } | Where-Object { $_ })[0]) },
    @{ Name = "ALLOWED_USER_IDS"; Expected = $ExpectedAllowedIds },
    @{ Name = "PROACTIVE_USER_IDS"; Expected = $ExpectedProactiveIds },
    @{ Name = "WORKSPACE_ROOT"; Expected = $expectedInstallRoot },
    @{ Name = "CODEX_WORKDIR"; Expected = $expectedInstallRoot },
    @{ Name = "GITHUB_DEFAULT_WORKDIR"; Expected = $expectedInstallRoot },
    @{ Name = "CODEX_BACKEND"; Expected = "sdk" },
    @{ Name = "CODEX_SDK_SANDBOX_MODE"; Expected = "danger-full-access" },
    @{ Name = "CODEX_SDK_APPROVAL_POLICY"; Expected = "never" },
    @{ Name = "CODEX_SDK_NETWORK_ACCESS_ENABLED"; Expected = "true" },
    @{ Name = "FINAL_ACTIONS_AUTO_OFFER"; Expected = "false" }
  )

  $failed = @()
  foreach ($check in $checks) {
    $actual = Get-DotEnvValue -Path $envPath -Name $check.Name
    if ($check.RequiredNonEmpty -and [string]::IsNullOrWhiteSpace($actual)) {
      $failed += "$($check.Name) vazio"
      continue
    }
    if ($check.ContainsKey("Expected") -and -not $check.Secret -and $actual -ne $check.Expected) {
      $failed += "$($check.Name) esperado '$($check.Expected)'"
    }
  }

  if ($failed.Count -gt 0) {
    throw "Preset do .env incompleto: $($failed -join '; ')"
  }

  Write-Output "Preset do .env validado: bot, acesso, workdir, SDK, rede e acoes finais estao configurados."
}

function Get-UserIdsFromUpdates {
  param(
    [string]$Token,
    [string]$BotUsername
  )

  $deadline = (Get-Date).AddSeconds(90)
  $askedForStart = $false
  $usedForgetfulOffset = $false
  $webhookInfo = Invoke-TelegramApi -Token $Token -Method "getWebhookInfo"
  if ($webhookInfo.ok -and $webhookInfo.result -and -not [string]::IsNullOrWhiteSpace([string]$webhookInfo.result.url)) {
    if ($AllowWebhookDeleteForUpdates) {
      Write-Warning "Webhook ativo detectado; removendo webhook sem descartar updates porque -AllowWebhookDeleteForUpdates foi usado."
      Invoke-TelegramApi -Token $Token -Method "deleteWebhook" -Query @{ drop_pending_updates = "false" } | Out-Null
    } else {
      throw "Webhook ativo detectado. Para descobrir usuario via getUpdates, rode com -AllowWebhookDeleteForUpdates ou informe -AllowedUserIds."
    }
  }

  do {
    try {
      $query = @{ limit = 100; timeout = 5; allowed_updates = '["message","callback_query","my_chat_member"]' }
      if ($AllowForgetOldUpdatesForDiscovery -and -not $usedForgetfulOffset) {
        Write-Warning "Usando offset negativo para descobrir usuario; o Telegram pode esquecer updates anteriores da fila."
        $query.offset = -20
        $query.limit = 20
        $usedForgetfulOffset = $true
      }
      $updates = Invoke-TelegramApi -Token $Token -Method "getUpdates" -Query $query
    } catch {
      $message = $_.Exception.Message
      if ($message -match "webhook" -and $AllowWebhookDeleteForUpdates) {
        Invoke-TelegramApi -Token $Token -Method "deleteWebhook" -Query @{ drop_pending_updates = "false" } | Out-Null
        continue
      }
      throw "Nao consegui usar getUpdates. Se houver webhook ativo, rode com -AllowWebhookDeleteForUpdates ou informe -AllowedUserIds. Detalhe: $message"
    }

    if ($updates.ok -and $updates.result) {
      $candidates = @()
      foreach ($update in @($updates.result)) {
        $from = $null
        if ($update.message -and $update.message.from) { $from = $update.message.from }
        elseif ($update.callback_query -and $update.callback_query.from) { $from = $update.callback_query.from }

        if ($from -and $from.id) {
          $candidates += [pscustomobject]@{
            Id = [string]$from.id
            Username = [string]$from.username
            FirstName = [string]$from.first_name
          }
        }
      }

      $unique = @($candidates | Sort-Object Id -Unique)
      if ($unique.Count -eq 1) {
        Write-Output "Usuario permitido descoberto via getUpdates: $($unique[0].Id)"
        return $unique[0].Id
      }
      if ($unique.Count -gt 1) {
        $list = ($unique | ForEach-Object { "$($_.Id) @$($_.Username) $($_.FirstName)" }) -join "; "
        Write-Output "Encontrei mais de um usuario recente: $list"
        $selected = Read-Host -Prompt "Digite o ID que deve ter acesso ao bot"
        if ([string]::IsNullOrWhiteSpace($selected)) {
          throw "ID vazio. Rode novamente e informe -AllowedUserIds se preferir."
        }
        return $selected.Trim()
      }
    }

    if (-not $askedForStart) {
      Write-Output "Tentei ler os updates recentes automaticamente, mas ainda nao encontrei usuario para autorizar."
      Write-Output "Se voce ja falou com @$BotUsername nas ultimas 24h, aguarde alguns segundos."
      Write-Output "Se nunca falou com este bot, abra o Telegram, procure @$BotUsername e envie /start uma unica vez."
      Write-Output "Se houver muitos updates antigos sem usuario, rerode com -AllowedUserIds ou com -AllowForgetOldUpdatesForDiscovery."
      $askedForStart = $true
    }

    Start-Sleep -Seconds 3
  } while ((Get-Date) -lt $deadline)

  throw "Nao encontrei update com usuario. Se voce ja falou com @$BotUsername e mesmo assim nao apareceu, informe -AllowedUserIds."
}

function Write-ParentEnv {
  param(
    [string]$InstallRoot,
    [string]$Token,
    [string]$BotUsername,
    [string]$AllowedIds,
    [string]$ProactiveIds
  )

  $envPath = Join-Path $InstallRoot ".env"
  $templatePath = Join-Path $InstallRoot ".env.example"
  $content = ""
  if (Test-Path -LiteralPath $envPath) {
    $content = Get-Content -LiteralPath $envPath -Raw
  } elseif (Test-Path -LiteralPath $templatePath) {
    $content = Get-Content -LiteralPath $templatePath -Raw
  }

  $installRootEnv = "%USERPROFILE%/.dex-agent"
  $primaryUserId = @($AllowedIds -split "," | ForEach-Object { $_.Trim() } | Where-Object { $_ })[0]
  if ([string]::IsNullOrWhiteSpace($ProactiveIds)) {
    $ProactiveIds = $primaryUserId
  }

  $content = Set-OrAppendEnvValue -Content $content -Name "BOT_TOKEN" -Value $Token
  $content = Set-OrAppendEnvValue -Content $content -Name "TELEGRAM_EXPECTED_USERNAME" -Value $BotUsername
  $content = Set-OrAppendEnvValue -Content $content -Name "TELEGRAM_SMOKE_CHAT_ID" -Value $primaryUserId
  $content = Set-OrAppendEnvValue -Content $content -Name "ALLOWED_USER_IDS" -Value $AllowedIds
  $content = Set-OrAppendEnvValue -Content $content -Name "PROACTIVE_USER_IDS" -Value $ProactiveIds
  $content = Set-OrAppendEnvValue -Content $content -Name "WORKSPACE_ROOT" -Value $installRootEnv
  $content = Set-OrAppendEnvValue -Content $content -Name "CODEX_WORKDIR" -Value $installRootEnv
  $content = Set-OrAppendEnvValue -Content $content -Name "GITHUB_DEFAULT_WORKDIR" -Value $installRootEnv
  $content = Set-OrAppendEnvValue -Content $content -Name "CODEX_BACKEND" -Value "sdk"
  $content = Set-OrAppendEnvValue -Content $content -Name "CODEX_SDK_SANDBOX_MODE" -Value "danger-full-access"
  $content = Set-OrAppendEnvValue -Content $content -Name "CODEX_SDK_APPROVAL_POLICY" -Value "never"
  $content = Set-OrAppendEnvValue -Content $content -Name "CODEX_SDK_NETWORK_ACCESS_ENABLED" -Value "true"
  $content = Set-OrAppendEnvValue -Content $content -Name "FINAL_ACTIONS_AUTO_OFFER" -Value "false"

  if ($DryRun) {
    Write-Output "[DRY-RUN] escrever .env em $envPath com BOT_TOKEN omitido no output."
    return
  }
  Set-Content -LiteralPath $envPath -Value $content -Encoding UTF8
}

Assert-Command -Name "git"
Assert-Command -Name "node"
Assert-Command -Name "npm"

$resolvedDevCloneRoot = [System.IO.Path]::GetFullPath($DevCloneRoot)
$resolvedDexAgentHome = [System.IO.Path]::GetFullPath($DexAgentHome)

Write-Step -Number "1/7" -Message "Preparando os repositorios locais."
if (-not $SkipDevClone) {
  Invoke-GitCloneOrUpdate -TargetPath $resolvedDevCloneRoot -RemoteUrl $RepoUrl -Label "clone de desenvolvimento"
}

if (-not $SkipParentUpdate) {
  Invoke-GitCloneOrUpdate -TargetPath $resolvedDexAgentHome -RemoteUrl $RepoUrl -Label "Dex Pai operacional"
}

Write-Step -Number "2/7" -Message "Validando o bot do Telegram pelo token."
$token = Get-BotToken
Write-Output "Chamando Telegram getMe para validar o token e descobrir o bot username."
try {
  $me = Invoke-TelegramApi -Token $token -Method "getMe"
} catch {
  $detail = $_.Exception.Message
  throw "Telegram getMe falhou para o BOT_TOKEN informado. O token pode estar incorreto, revogado, incompleto ou copiado com caractere errado. Gere ou copie novamente no BotFather e rode o instalador de novo. Detalhe sanitizado: $detail"
}
if (-not $me.ok -or -not $me.result.username) {
  throw "Telegram getMe falhou para o BOT_TOKEN informado."
}
$botUsername = [string]$me.result.username
$expectedUsername = $ExpectedBotUsername.Trim().TrimStart("@")
if (-not [string]::IsNullOrWhiteSpace($expectedUsername) -and $botUsername -ne $expectedUsername) {
  throw "Telegram getMe retornou @$botUsername, mas o bot esperado era @$expectedUsername. Parei sem gravar configuracao para evitar instalar o bot errado."
}
Write-Output "Bot validado: @$botUsername"

Write-Step -Number "3/7" -Message "Descobrindo o usuario autorizado."
if ([string]::IsNullOrWhiteSpace($AllowedUserIds)) {
  $existingEnvPath = Join-Path $resolvedDexAgentHome ".env"
  $existingAllowedUserIds = Get-DotEnvValue -Path $existingEnvPath -Name "ALLOWED_USER_IDS"
  if (-not [string]::IsNullOrWhiteSpace($existingAllowedUserIds)) {
    Write-Output "ALLOWED_USER_IDS existente encontrado no Dex Pai; preservando acesso atual. Para trocar o usuario permitido, rode com -AllowedUserIds."
    $AllowedUserIds = $existingAllowedUserIds
  } else {
    $AllowedUserIds = Get-UserIdsFromUpdates -Token $token -BotUsername $botUsername
  }
}
if ([string]::IsNullOrWhiteSpace($ProactiveUserIds)) {
  $existingEnvPath = Join-Path $resolvedDexAgentHome ".env"
  $existingProactiveUserIds = Get-DotEnvValue -Path $existingEnvPath -Name "PROACTIVE_USER_IDS"
  if (-not [string]::IsNullOrWhiteSpace($existingProactiveUserIds)) {
    Write-Output "PROACTIVE_USER_IDS existente encontrado no Dex Pai; preservando destino proativo atual. Para trocar, rode com -ProactiveUserIds."
    $ProactiveUserIds = $existingProactiveUserIds
  } else {
    $ProactiveUserIds = $AllowedUserIds
  }
}

Write-Step -Number "4/7" -Message "Gravando a configuracao local do Dex Pai."
Write-ParentEnv -InstallRoot $resolvedDexAgentHome -Token $token -BotUsername $botUsername -AllowedIds $AllowedUserIds -ProactiveIds $ProactiveUserIds
Assert-ParentEnvPreset -InstallRoot $resolvedDexAgentHome -ExpectedBotUsername $botUsername -ExpectedAllowedIds $AllowedUserIds -ExpectedProactiveIds $ProactiveUserIds

if (-not $DryRun) {
  Push-Location -LiteralPath $resolvedDexAgentHome
  try {
    Write-Step -Number "5/7" -Message "Instalando dependencias."
    npm install

    Write-Step -Number "6/7" -Message "Rodando verificacoes locais."
    npm run healthcheck
    npm run env:check

    if ($RunTelegramLiveCheck) {
      npx tsx scripts/healthcheck.ts --telegram-live
    }
    if ($RunTelegramSmoke) {
      npm run telegram:smoke
    }
    if ($Start) {
      Write-Step -Number "7/7" -Message "Iniciando o Dex Agent em background."
      powershell -ExecutionPolicy Bypass -File (Join-Path $resolvedDexAgentHome "scripts\start-dex-agent.ps1")
    } else {
      Write-Step -Number "7/7" -Message "Instalacao pronta. Inicio automatico nao solicitado."
    }
  } finally {
    Pop-Location
  }
}

[pscustomobject]@{
  Ok = $true
  DevCloneRoot = $resolvedDevCloneRoot
  DexAgentHome = $resolvedDexAgentHome
  BotUsername = $botUsername
  AllowedUserIds = $AllowedUserIds
  ProactiveUserIds = $ProactiveUserIds
  Started = [bool]$Start
  TelegramLiveCheck = [bool]$RunTelegramLiveCheck
  TelegramSmoke = [bool]$RunTelegramSmoke
} | ConvertTo-Json -Depth 4
