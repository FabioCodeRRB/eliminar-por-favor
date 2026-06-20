# Caminho do arquivo de configuração
$configPath = "C:\Users\fruybal\Documents\Rotina.json"

# Caminho do log diário
$logPath = "C:\Users\fruybal\Documents\AlarmesLog"
if (-not (Test-Path $logPath)) { New-Item -ItemType Directory -Path $logPath | Out-Null }

$hoy = (Get-Date).ToString("yyyy-MM-dd")
$logFile = "$logPath\$hoy.txt"

# Se o alarme já disparou hoje → não recriar nada
if (Test-Path $logFile) {
    Write-Output "O alarme ja disparou hoje. Nada sera criado."
    exit
}
--Alarme prcomentaario de teste_ aha


# Verifica se o arquivo de configuração existe
if (-Not (Test-Path $configPath)) {
    Write-Output "Arquivo de configuracao nao encontrado."
    exit
}

# Lê o JSON
$config = Get-Content $configPath | ConvertFrom-Json

# Se rotina não está ativa → sair
if ($config.Ativo -ne "Sim") {
    Write-Output "Rotina desativada. Nada sera criado."
    exit
}
okasdfoagi asdas

# SEMPRE APAGA OS ALARMES ANTIGOS
Get-ScheduledTask | Where-Object {$_.Description -eq "Alarme Fabio"} | Unregister-ScheduledTask -Confirm:$false


##############################################
# FUNÇÃO CRIAR ALARME COM TIMER AUTOMÁTICO
##############################################

function Criar-Alarme {
    param(
        [string]$Nome,
        [string]$Hora
    )

    $horaHoje = [datetime]::ParseExact($Hora, "HH:mm", $null)

    if ((Get-Date) -gt $horaHoje) {
        Write-Output "Ignorando $Nome ($Hora) porque a hora ja passou hoje."
        return
    }

    $minutos = switch -Wildcard ($Nome) {
        "*Bloco Final*" { 50 }
        "*Bloco*" { 45 }
        "*PausaRapida*" { 5 }
        "*Pausa da Manhã*" { 20 }
        "*Pausa Almoço*" { 30 }
        default { 0 }
    }

    $logFileLiteral = $logFile.Replace("\", "\\")

    if ($minutos -gt 0) {
        $argumento = "-WindowStyle Hidden -File `"`"C:\Users\fruybal\Documents\Timer.ps1`"`" -Minutos $minutos -Titulo `"`"$Nome`"`"; New-Item -ItemType File -Path `"`"$logFileLiteral`"`" -Force | Out-Null"
    }
    else {

#$argumento = "-WindowStyle Hidden -Command `"Add-Type -AssemblyName PresentationFramework; [System.Windows.MessageBox]::Show('$Nome'); New-Item -ItemType File -Path '$logFileLiteral' -Force | Out-Null`""

$argumento = "-ExecutionPolicy Bypass -WindowStyle Hidden -File `"`"C:\Users\fruybal\Documents\Timer.ps1`"`" -Minutos $minutos -Titulo `"`"$Nome`"`""

    }

    $acao = New-ScheduledTaskAction -Execute "powershell.exe" -Argument $argumento
    $gatilho = New-ScheduledTaskTrigger -Daily -At $horaHoje

    # ESSENCIAL: rodar na sessão do usuário
    $principal = New-ScheduledTaskPrincipal -UserId $env:USERNAME -LogonType Interactive -RunLevel Limited

    Register-ScheduledTask -TaskName $Nome -Action $acao -Trigger $gatilho -Description "Alarme Fabio" -Principal $principal -Force
}


##############################################
# DEFINIR JORNADA
##############################################

$Hoje = (Get-Date).DayOfWeek.ToString()

if ($config.DiasAtivos -contains $Hoje) {
    $tipo = "Inteira"
} elseif ($config.DiasMeiaJornada -contains $Hoje) {
    $tipo = "Meia"
} else {
    Write-Output "Hoje ($Hoje) nao esta na rotina. Nada sera criado."
    exit
}

if ($config.TipoJornada -eq "Inteira") { $tipo = "Inteira" }
if ($config.TipoJornada -eq "Meia") { $tipo = "Meia" }


##############################################
# CRIAR ALARMES
##############################################

if ($tipo -eq "Inteira") {

Criar-Alarme "Ritual de Início" "08:00"
Criar-Alarme "Bloco 01.01 - Foco" "08:15"
Criar-Alarme "PausaRapida - 01A" "09:00"
Criar-Alarme "Bloco 01.02 - Foco" "09:05"
Criar-Alarme "PausaRapida - 01B" "09:50"
Criar-Alarme "Bloco 01.03 - Foco" "09:55"

Criar-Alarme "07-Pausa da Manhã" "10:40"

Criar-Alarme "Bloco 02.01 - Foco" "11:00"
Criar-Alarme "09-Pausa3" "11:45"
Criar-Alarme "Bloco 02.02 - Foco" "11:50"
Criar-Alarme "PausaRapida - 02A" "12:35"
Criar-Alarme "Bloco 02.03 - Foco" "12:40"
Criar-Alarme "PausaRapida - 02B" "13:25"

Criar-Alarme "Pausa Almoço" "13:30"

Criar-Alarme "Bloco 03.01 - Foco" "13:55"
Criar-Alarme "PausaRapida - 03A" "14:40"
Criar-Alarme "Bloco 03.02 - Foco" "14:45"
Criar-Alarme "PausaRapida - 03B" "15:30"
Criar-Alarme "Bloco 03.03 - Foco" "15:35"

Criar-Alarme "Pausa Final - Leve" "16:20"
Criar-Alarme "Bloco Final - Meia Hora" "16:25"
Criar-Alarme "Ritual de Encerramento" "16:55"
Criar-Alarme "Fim do Dia" "17:00"

} else {

Criar-Alarme "Ritual de Início" "08:00"
Criar-Alarme "Bloco 01.01 - Foco" "08:15"
Criar-Alarme "PausaRapida - 01A" "09:00"
Criar-Alarme "Bloco 01.02 - Foco" "09:05"
Criar-Alarme "PausaRapida - 01B" "09:50"
Criar-Alarme "Bloco 01.03 - Foco" "09:55"

Criar-Alarme "07-Pausa da Manhã" "10:40"

Criar-Alarme "Bloco 02.01 - Foco" "11:00"
Criar-Alarme "09-Pausa3" "11:45"
Criar-Alarme "Bloco 02.02 - Foco" "11:50"
Criar-Alarme "PausaRapida - 02A" "12:35"
Criar-Alarme "Bloco 02.03 - Foco" "12:40"
Criar-Alarme "PausaRapida - 02B" "13:25"
Criar-Alarme "Bloco 02.04 - Foco" "13:30"

Criar-Alarme "Salida Casa + Comida" "14:15"
Criar-Alarme "Bloco 03.01 - Foco" "15:05"
Criar-Alarme "PausaRapida - 03A" "15:55"
Criar-Alarme "Bloco 03.02 - Foco" "16:00"

Criar-Alarme "Ritual de Encerramento" "16:50"
Criar-Alarme "Fim do Dia" "17:00"
}

Write-Output "Alarmes criados para jornada: $tipo"
