<#
.SYNOPSIS
    Script de Diagnóstico y Reparación Nivel 1 (Help Desk - Visual Enhanced)
    Diseñado para lectura rápida y fácil interpretación.
#>

# --- 1. Verificación de Administrador ---
$currentPrincipal = New-Object Security.Principal.WindowsPrincipal([Security.Principal.WindowsIdentity]::GetCurrent())
if (-not $currentPrincipal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
    Write-Host "⚠️  PERMISOS INSUFICIENTES" -ForegroundColor Red
    Write-Host "   Este script requiere permisos de Administrador." -ForegroundColor Gray
    Write-Host "   Reiniciando automáticamente..." -ForegroundColor Yellow
    Start-Sleep -Seconds 2
    Start-Process powershell.exe "-NoProfile -ExecutionPolicy Bypass -File `"$PSCommandPath`"" -Verb RunAs
    Exit
}

# --- 2. Funciones de Utilidad y Visualización ---

function Pause-Script {
    Write-Host "`n🔽 Presione cualquier tecla para volver al menú..." -ForegroundColor DarkGray
    $null = $Host.UI.RawUI.ReadKey("NoEcho,IncludeKeyDown")
}

function Write-Header {
    Param([string]$Title)
    Clear-Host
    Write-Host "============================================================" -ForegroundColor DarkCyan
    Write-Host "   $Title" -ForegroundColor White
    Write-Host "============================================================" -ForegroundColor DarkCyan
    Write-Host ""
}

function Draw-Bar {
    Param([int]$Percent)
    $chars = 20
    $filled = [math]::Round(($Percent / 100) * $chars)
    if ($filled -gt $chars) { $filled = $chars }
    $empty = $chars - $filled
    $bar = "█" * $filled + "▒" * $empty
    
    $color = "Green"
    if ($Percent -gt 70) { $color = "Yellow" }
    if ($Percent -gt 90) { $color = "Red" }
    
    Write-Host "   [$bar] $Percent%" -ForegroundColor $color -NoNewline
}

function Write-Status {
    Param([string]$Label, [string]$Value, [string]$Color)
    Write-Host "   Step: " -NoNewline -ForegroundColor DarkGray
    Write-Host "$Label " -NoNewline -ForegroundColor White
    Write-Host ("." * (40 - $Label.Length)) -NoNewline -ForegroundColor DarkGray
    Write-Host " [ $Value ]" -ForegroundColor $Color
}

function Run-ExternalTool {
    Param([string]$Command, [string]$Args)
    if (Get-Command $Command -ErrorAction SilentlyContinue) {
        Write-Host "`n🚀 Iniciando herramienta externa: $Command..." -ForegroundColor Cyan
        Start-Process $Command -ArgumentList $Args -NoNewWindow -Wait
    } else {
        Write-Host "`n⛔ ERROR: Herramienta no encontrada ($Command)" -ForegroundColor Red
    }
}

# --- 3. Bucle Principal del Menú ---
do {
    Clear-Host
    Write-Host "╔══════════════════════════════════════════════════╗" -ForegroundColor Cyan
    Write-Host "║    HERRAMIENTA DE SOPORTE - NIVEL 1 (VISUAL)     ║" -ForegroundColor White
    Write-Host "╚══════════════════════════════════════════════════╝" -ForegroundColor Cyan
    
    # - Menú Principal
    Write-Host " 0] TAREAS GENERALES Y UTILIDADES" -ForegroundColor Gray
    Write-Host " 1] REPARAR Y LIMPIAR WINDOWS" -ForegroundColor Gray
    Write-Host " 2] DISCO – DIAGNÓSTICO Y REPARACIÓN" -ForegroundColor Gray
    Write-Host " 3] RED – DIAGNÓSTICO Y REPARACIÓN" -ForegroundColor Gray
    Write-Host " 4] PROCESOS Y SERVICIOS" -ForegroundColor Gray
    Write-Host " 5] USUARIOS Y SESIONES" -ForegroundColor Gray
    Write-Host " 6] RECURSOS COMPARTIDOS Y ACCESOS" -ForegroundColor Gray
    Write-Host " 7] IMPRESORAS" -ForegroundColor Gray
    Write-Host " 8] SEGURIDAD" -ForegroundColor Gray
    Write-Host " 9] SOFTWARE INSTALADO" -ForegroundColor Gray
    Write-Host "10] HARDWARE" -ForegroundColor Gray
    Write-Host "11] INTERNET Y NAVEGADORES" -ForegroundColor Gray
    Write-Host "12] OPCIONES AVANZADAS" -ForegroundColor Gray
    Write-Host " Q] SALIR" -ForegroundColor Red
    Write-Host "----------------------------------------------------" -ForegroundColor DarkCyan
    
    $mainChoice = Read-Host " Seleccione una opción"

    Switch ($mainChoice) {
        # 0] TAREAS GENERALES
        "0" {
            Write-Header "0] TAREAS GENERALES"
            Write-Host "a] Última vez que se reinició la PC"
            Write-Host "b] Información general de Windows"
            Write-Host "c] Uso del sistema (CPU/RAM)"
            Write-Host "d] Logs de eventos críticos"
            Write-Host "e] Estado del Antivirus"
            Write-Host "f] Información básica hardware"
            
            $sub = Read-Host "Opción"
            Switch ($sub) {
                "a" { 
                    $os = Get-CimInstance Win32_OperatingSystem
                    $uptime = (Get-Date) - $os.LastBootUpTime
                    Write-Host "`n⏳ TIEMPO DE ACTIVIDAD:" -ForegroundColor Yellow
                    Write-Host "   Fecha Reinicio: " -NoNewline
                    Write-Host "$($os.LastBootUpTime)" -ForegroundColor Cyan
                    Write-Host "   Días encendida: " -NoNewline
                    Write-Host "$($uptime.Days) días y $($uptime.Hours) horas" -ForegroundColor White
                }
                "b" { 
                    $osInfo = Get-CimInstance Win32_OperatingSystem
                    $csInfo = Get-CimInstance Win32_ComputerSystem
                    
                    Write-Host "`n📄 INFORMACIÓN DE WINDOWS:" -ForegroundColor Yellow
                    [PSCustomObject]@{
                        Sistema      = $osInfo.Caption
                        Versión      = $osInfo.Version
                        Build        = $osInfo.BuildNumber
                        Arquitectura = $osInfo.OSArchitecture
                        NombrePC     = $csInfo.Name
                    } | Format-List
                }
                "c" { 
                    $mem = Get-Process | Measure-Object -Property WorkingSet -Sum
                    $cpu = Get-CimInstance Win32_Processor | Select-Object -ExpandProperty LoadPercentage
                    $ramUsada = [math]::round($mem.Sum / 1MB)
                    $color = if ($ramUsada -gt 4000) { "Red" } elseif ($ramUsada -gt 2000) { "Yellow" } else { "Green" }
                    
                    Write-Host "`n📈 USO DEL SISTEMA:" -ForegroundColor Yellow
                    Write-Host "   RAM Usada:  $($ramUsada) MB" -ForegroundColor $color
                    Write-Host "   Carga CPU:  $($cpu) %" -ForegroundColor (if ($cpu -gt 80) { "Red" } elseif ($cpu -gt 50) { "Yellow" } else { "Green" })
                }
                "d" { 
                    Write-Host "`n🚨 ÚLTIMOS 50 ERRORES CRÍTICOS:" -ForegroundColor Yellow
                    $logs = Get-EventLog -LogName System -EntryType Error,Warning -Newest 50
                    if ($logs) {
                        foreach ($log in $logs) {
                            $color = if ($log.EntryType -eq 'Error') { "Red" } else { "Yellow" }
                            Write-Host "   [$($log.EntryType.ToString().ToUpper())] " -NoNewline -ForegroundColor $color
                            Write-Host "$($log.TimeGenerated.ToString('HH:mm')) - $($log.Source)" -ForegroundColor White
                        }
                    } else {
                        Write-Host "   ✅ No se encontraron errores recientes." -ForegroundColor Green
                    }
                }
                "e" { 
                    $status = Get-MpComputerStatus
                    Write-Host "`n🛡️ ESTADO DE SEGURIDAD:" -ForegroundColor Yellow
                    if ($status.AntivirusEnabled) { Write-Status "Antivirus" "ACTIVO" "Green" } else { Write-Status "Antivirus" "DESACTIVADO" "Red" }
                    if ($status.Antispyware_Activo) { Write-Status "Antivirus Spyware" "ACTIVO" "Green" } else { Write-Status "Antivirus" "DESACTIVADO" "Red" }
                    if ($status.RealTimeProtectionEnabled) { Write-Status "Protección Real" "ACTIVO" "Green" } else { Write-Status "Protección Real" "DESACTIVADO" "Red" }
                }
                "f" { 
                    $hw = Get-CimInstance Win32_ComputerSystem
                    Write-Host "`n💻 FICHA TÉCNICA:" -ForegroundColor Yellow
                    Write-Status "Marca" $hw.Manufacturer "White"
                    Write-Status "Modelo" $hw.Model "White"
                }
            }
            Pause-Script
        }

        # 1] REPARAR Y LIMPIAR WINDOWS
        "1" {
            Write-Header "1] REPARAR Y LIMPIAR WINDOWS"
            Write-Host "a] Reparación parcial (Contadores Perf)"
            Write-Host "b] Reparación completa (SFC + DISM)"
            Write-Host "c] Limpieza del sistema (Temp, DNS)"
            Write-Host "d] Borrar logs acumulados"
            Write-Host "e] Reiniciar servicios Windows Update"
            Write-Host "f] Estado de Windows Update"

            $sub = Read-Host "Opción"
            Switch ($sub) {
                "a" { 
                    Write-Host "`n🔧 Reparando contadores..." -ForegroundColor Cyan
                    lodctr -R; winmgmt /resyncperf
                    Write-Host "   ✅ Contadores reconstruidos correctamente." -ForegroundColor Green 
                }
                "b" { 
                    Write-Host "`n🩺 DIAGNÓSTICO PROFUNDO (Puede tardar 20-30 min)..." -ForegroundColor Yellow
                    Write-Host "   1. Ejecutando SFC (System File Checker)..." -ForegroundColor Cyan
                    sfc /scannow
                    Write-Host "   2. Ejecutando DISM (Restaurar Salud)..." -ForegroundColor Cyan
                    Dism /Online /Cleanup-Image /RestoreHealth
                    Write-Host "`n🎉 Mantenimiento finalizado." -ForegroundColor Green
                }
                "c" { 
                    Write-Host "`n🧹 Limpiando basura del sistema..." -ForegroundColor Cyan
                    Remove-Item "$env:TEMP\*" -Recurse -Force -ErrorAction SilentlyContinue | Out-Null
                    Clear-DnsClientCache
                    Write-Status "Archivos Temporales" "BORRADOS" "Green"
                    Write-Status "Caché DNS" "FLUSHED" "Green"
                }
                "d" { 
                    Write-Host "`n🗑️ Eliminando historiales de eventos..." -ForegroundColor Cyan
                    Get-EventLog -List | ForEach-Object { Clear-EventLog -LogName $_.Log } 
                    Write-Host "   ✅ Todos los logs han sido vaciados." -ForegroundColor Green
                }
                "e" { 
                    Write-Host "`n🔄 Reiniciando Windows Update..." -ForegroundColor Cyan
                    Stop-Service wuauserv, bits, cryptsvc -ErrorAction SilentlyContinue
                    Write-Host "   ...Servicios detenidos." -ForegroundColor Gray
                    Start-Sleep -Seconds 2
                    Start-Service wuauserv, bits, cryptsvc
                    Write-Status "Servicio W.Update" "REINICIADO" "Green"
                }
                "f" { Write-Host "   📄 Abriendo log en bloc de notas..."; Get-WindowsUpdateLog }
            }
            Pause-Script
        }

        # 2] DISCO
        "2" {
            Write-Header "2] DISCO – DIAGNÓSTICO Y REPARACIÓN"
            Write-Host "a] Diagnóstico básico (chkdsk read-only)"
            Write-Host "b] Reparación completa (Programar chkdsk /f)"
            Write-Host "c] Reparación rápida NTFS (requiere reinicio)"
            Write-Host "d] Ver SMART del disco (Requiere smartctl)"
            Write-Host "e] Ver espacio en disco"

            $sub = Read-Host "Opción"
            Switch ($sub) {
                "a" { Write-Host "`n🔍 Escaneando disco (Modo Lectura)..." -ForegroundColor Cyan; chkdsk }
                "b" { 
                    Write-Host "`n⚠️ PRECAUCIÓN" -ForegroundColor Yellow
                    $confirm = Read-Host "¿Desea programar reparación al reiniciar? (S/N)"
                    if ($confirm -eq 'S') { 
                        chkdsk /f
                        Write-Host "`n✅ Programado. Por favor REINICIE SU PC." -ForegroundColor Green 
                    }
                }
                "c" { 
                    # Spotfix es mucho mas rapido en Win8+
                    $k = Read-Host "¿Programar CHKDSK /SpotFix (Rápido)? (S/N)"
                    if ($k -eq 'S') { chkdsk /spotfix; Write-Host "✅ Programado." -ForegroundColor Green }
                }
                "d" { Run-ExternalTool "smartctl" "-a /dev/sda" } 
                "e" { 
                    Write-Host "`n💾 ESPACIO EN DISCO:" -ForegroundColor Yellow
                    Get-PSDrive -PSProvider FileSystem | Select-Object Name, @{N='Total GB';E={[math]::Round($_.Free / 1GB + $_.Used / 1GB, 2)}}, @{N='Usado GB';E={[math]::Round($_.Used / 1GB, 2)}}, Root | 
                    Format-Table -AutoSize | Out-Host
                    Write-Host "`nESPACIO LIBRE:" -ForegroundColor Yellow
                    $drives = Get-PSDrive -PSProvider FileSystem
                    foreach ($d in $drives) {
                        if ($d.Used -gt 0) {
                            $total = $d.Used + $d.Free
                            $pct = [math]::Round(($d.Used / $total) * 100)
                            Write-Host "   Unidad $($d.Name): " -NoNewline -ForegroundColor White
                            Draw-Bar $pct
                            Write-Host " (Libre: $([math]::Round($d.Free/1GB,2)) GB)" -ForegroundColor Gray
                        }
                    }
                }
            }
            Pause-Script
        }

        # 3] RED
        "3" {
            Write-Header "3] RED – DIAGNÓSTICO Y REPARACIÓN"
            Write-Host "a] Configuración completa (IP/DNS)"
            Write-Host "b] Pruebas de conectividad (Ping)"
            Write-Host "c] Test de resolución DNS (nslookup)"
            Write-Host "d] Puertos abiertos (netstat)"
            Write-Host "e] Comprobar estado de Firewall"
            Write-Host "f] Reset completo de red (Winsock/IP)"
            Write-Host "g] Test de velocidad (Requiere speedtest-cli)"
            Write-Host "i] Liberar y Renovar IP"

            $sub = Read-Host "Opción"
            Switch ($sub) {
                "a" { ipconfig /all }
                "b" { 
                    Write-Host "`n📡 TEST DE CONEXIÓN:" -ForegroundColor Yellow
                    $ping = Test-Connection google.com -Count 1 -ErrorAction SilentlyContinue
                    if ($ping) {
                        Write-Status "Internet (Google)" "ONLINE" "Green"
                        Write-Host "   Latencia: $($ping.ResponseTime)ms" -ForegroundColor Gray
                        Write-Host "   TTL: $($ping.TimeToLive)ms" -ForegroundColor Gray 
                    } else {
                        Write-Status "Internet (Google)" "OFFLINE" "Red"
                    }
                }
                "c" { 
                    Write-Host "`n🔍 RESOLUCIÓN DE NOMBRES:" -ForegroundColor Yellow
                    try {
                        $dns = Resolve-DnsName google.com -ErrorAction Stop
                        Write-Status "DNS Server" "FUNCIONANDO" "Green"
                        Write-Host "   IP Resuelta: $($dns.IPAddress[0])" -ForegroundColor Gray
                        Write-Host "`n❓ INFORMACION (google.com):" -ForegroundColor Yellow
                        Resolve-DnsName google.com | 
                        Select-Object Name, Type, TTL, IPAddress | 
                        Format-Table -AutoSize | Out-Host
                    } catch {
                        Write-Status "DNS Server" "FALLO" "Red"
                    }
                }
                 "d" { 
                    Write-Host "`n 🔓 PUERTOS Y CONEXIONES ACTIVAS:" -ForegroundColor Yellow
                    Write-Host " (LISTEN, ESTABLISHED, CLOSED_WAIT, TIME_WAIT, etc.)" -ForegroundColor Gray
                    
                    # Usamos Get-NetTCPConnection para obtener objetos de datos estructurados
                    $conns = Get-NetTCPConnection | Where-Object { 
                        $_.State -ne 'Close' -and $_.State -ne 'Unknown'
                    } | Sort-Object LocalPort | Select-Object -First 100
                    
                    # Dibujamos la cabecera
                    Write-Host " ────────────────────────────────────────────────────────────" -ForegroundColor DarkCyan
                    Write-Host " PROTO  | PUERTO LOCAL       | ESTADO        | PID/PROCESO " -ForegroundColor DarkCyan
                    Write-Host " ────────────────────────────────────────────────────────────" -ForegroundColor DarkCyan
                    
                    foreach ($c in $conns) {
                        # Determinamos el color basado en el estado
                        $color = "White"
                        $statusText = $c.State.ToString().ToUpper()

                        Switch ($statusText) {
                            "LISTEN" { $color = "Green"; $icon = "🟢" } # Listo para aceptar conexiones
                            "ESTABLISHED" { $color = "Cyan"; $icon = "🔵" } # Conexión activa
                            "CLOSE_WAIT" { $color = "Yellow"; $icon = "🟡" } # El par cerró, esperando que el local cierre (Advertencia)
                            "TIME_WAIT" { $color = "DarkGray"; $icon = "⚫" } # Puerto en enfriamiento/espera (Normal)
                            default { $color = "Red"; $icon = "🔴" } # Cualquier otro estado problemático
                        }

                        # Buscamos el nombre del proceso (si no es SYSTEM)
                        $processName = ""
                        if ($c.OwningProcess -ne 0) {
                            $process = Get-Process -Id $c.OwningProcess -ErrorAction SilentlyContinue
                            $processName = if ($process) { $process.ProcessName } else { "PID: $($c.OwningProcess)" }
                        } else {
                            $processName = "SYSTEM"
                        }

                        # Formato manual para alineación
                        $line = "{0,-6} | {1,-20} | {2,-13} | {3}" -f 
                                    $c.StateName, 
                                    "$($c.LocalAddress):$($c.LocalPort)", 
                                    $statusText, 
                                    $processName
                        
                        Write-Host " $icon " -NoNewline -ForegroundColor $color
                        Write-Host $line -ForegroundColor White
                    }
                    Write-Host " ────────────────────────────────────────────────────────────" -ForegroundColor DarkCyan
                    Write-Host " (Mostrando los primeros 100 puertos no cerrados.)" -ForegroundColor Gray
                }
                "e" {
                     Write-Host "`n🔥 ESTADO FIREWALL DE WINDOWS:" -ForegroundColor Yellow
                     $profiles = Get-NetFirewallProfile
                        foreach ($p in $profiles) {
                            $estado = if ($p.Enabled -eq $true) { "ACTIVO" } else { "INACTIVO" }
                            $color = if ($p.Enabled -eq $true) { "Green" } else { "Red" }
                            Write-Host "   Perfil $($p.Name): " -NoNewline -ForegroundColor White
                            Write-Host "[$estado]" -ForegroundColor $color
                    }
                    Write-Host "`n📝 REGLAS INBOUND MÁS RECIENTES:" -ForegroundColor Yellow
                    Get-NetFirewallRule -Direction Inbound -Action Allow | 
                    Sort-Object CreationTime -Descending | Select-Object -First 5 DisplayName, Enabled, Description | 
                    Format-Table -AutoSize | Out-Host
                }

                "f" { 
                    netsh winsock reset
                    netsh int ip reset
                    ipconfig /flushdns
                    Write-Host "`n⚠️  RED REINICIADA DE FÁBRICA." -ForegroundColor Yellow
                    Write-Host "    Debe reiniciar el PC para aplicar cambios." -ForegroundColor Red
                }
                "g" { Run-ExternalTool "speedtest-cli" "" }
                "i" {
                    Write-Header "3] RED – LIBERAR Y RENOVAR IP"
                    Write-Host "`n🔄 Reiniciando configuración de red (Release/Renew)..." -ForegroundColor Cyan
                    
                    Write-Status "Paso 1" "Liberando dirección IP (ipconfig /release)" "Yellow"
                    ipconfig /release | Out-Host # Muestra la salida del comando
                    
                    Start-Sleep -Seconds 2 # Pequeña pausa
                    
                    Write-Status "Paso 2" "Renovando dirección IP (ipconfig /renew)" "Yellow"
                    ipconfig /renew | Out-Host # Muestra la salida del comando
                    
                    Start-Sleep -Seconds 1 # Pequeña pausa
                    
                    Write-Host "`n✅ Proceso completado." -ForegroundColor Green
                    Write-Host "   Su nueva configuración IP es:" -ForegroundColor White
                    
                    # Muestra el estado actual de la IP de forma concisa
                    ipconfig | Select-String -Pattern "IPv4 Address", "Default Gateway" -Context 0, 1 | ForEach-Object {
                        Write-Host "   - $($_.Line.Trim())" -ForegroundColor DarkGray
                    }
                }
            }
            Pause-Script
        }

        # 4] PROCESOS
        "4" {
            Write-Header "4] PROCESOS Y SERVICIOS"
            Write-Host "a] Servicios detenidos (Automáticos)"
            Write-Host "b] Reiniciar servicios comunes (Spooler, Audio)"
            Write-Host "c] Procesos Top 10 CPU"
            Write-Host "d] Finalizar proceso por Nombre"
            Write-Host "e] Programas que inician con Windows"

            $sub = Read-Host "Opción"
            Switch ($sub) {
                "a" { 
                    Write-Host "`n🛑 SERVICIOS CRÍTICOS DETENIDOS:" -ForegroundColor Yellow
                    $services = Get-Service | Where-Object { $_.StartType -eq 'Automatic' -and $_.Status -eq 'Stopped' }
                    if ($services) {
                        foreach ($s in $services) {
                            Write-Host "   [ DETENIDO ] " -ForegroundColor Red -NoNewline
                            Write-Host $s.DisplayName -ForegroundColor White
                        }
                    } else {
                        Write-Host "   ✅ Todos los servicios automáticos están corriendo." -ForegroundColor Green
                    }
                }
                "b" { 
                    Write-Host "`n🔄 Reiniciando Impresora y Audio..."
                    Restart-Service Spooler, Audiosrv -Force
                    Write-Status "Cola de Impresión" "OK" "Green"
                    Write-Status "Audio de Windows" "OK" "Green"
                }
                "c" { 
                    Write-Host "`n🔝 PROCESOS TOP 10 POR USO DE CPU:" -ForegroundColor Yellow
                    Get-Process | Sort-Object CPU -Descending | Select-Object -First 10 | 
                    Select-Object ProcessName, Id, @{N='CPU (s)';E={[math]::Round($_.CPU, 1)}}, @{N='RAM (MB)';E={[math]::Round($_.WorkingSet / 1MB, 2)}} |
                    Format-Table -AutoSize | Out-Host

                    Write-Host "`n🔥 TOP 5 PROCESOS (Uso CPU):" -ForegroundColor Yellow
                    Get-Process | Sort-Object CPU -Descending | Select-Object -First 5 | ForEach-Object {
                        Write-Host "   $($_.ProcessName.PadRight(20)) : " -NoNewline
                        Write-Host "$([math]::Round($_.CPU,0)) s" -ForegroundColor Cyan
                    }
                }
                "d" { 
                    $pName = Read-Host "Nombre del proceso (ej: chrome)"
                    Stop-Process -Name $pName -Force -ErrorAction SilentlyContinue
                    Write-Host "   ☠️  Orden de finalización enviada a '$pName'." -ForegroundColor Yellow
                }
                "e" { 
                    Write-Host "`n🚀 INICIO DE WINDOWS:" -ForegroundColor Yellow
                    Get-CimInstance Win32_StartupCommand | Select-Object Name, Command, User | Format-Table -AutoSize
                }
            }
            Pause-Script
        }

        # 5] USUARIOS
        "5" {
            Write-Header "5] USUARIOS Y SESIONES"
            Write-Host "a] Ver usuarios locales"
            Write-Host "b] Info usuario actual"
            Write-Host "c] Ver políticas (GPO)"
            Write-Host "d] Crear/Restablecer contraseña local"

            $sub = Read-Host "Opción"
            Switch ($sub) {
                "a" { 
                    Write-Host "`n👥 LISTA DE USUARIOS:" -ForegroundColor Yellow
                    $users = Get-LocalUser
                    foreach ($u in $users) {
                        $estado = if ($u.Enabled) { "HABILITADO" } else { "BLOQUEADO " }
                        $color = if ($u.Enabled) { "Green" } else { "Red" }
                        Write-Host "   👤 $($u.Name.PadRight(15)) --> " -NoNewline
                        Write-Host "[ $estado ]" -ForegroundColor $color
                    }
                    Write-Host "`nDESCRIPCION:" -ForegroundColor Yellow
                    Get-LocalUser | Select-Object Name, Description, Enabled | Format-Table -AutoSize | Out-Host
                }
                "b" { whoami /all }
                "c" { gpresult /R }
                "d" { Write-Host "`n👥 GESTIÓN DE USUARIO LOCAL:" -ForegroundColor Yellow
                    Write-Host "   1] Crear nuevo usuario local"
                    Write-Host "   2] Restablecer contraseña de usuario existente"
                    
                    $action = Read-Host "Seleccione la acción (1/2)"
                    
                    Switch ($action) {
                        "1" {
                            $uName = Read-Host "Nombre del nuevo usuario"
                            $uPass = Read-Host "Contraseña (se mostrará en pantalla)" -AsSecureString
                            $uDesc = Read-Host "Descripción opcional"

                            try {
                                # Crea el usuario
                                New-LocalUser -Name $uName -Password $uPass -Description $uDesc -Force
                                
                                # Opcional: Agregar al grupo de Administradores
                                $addAdmin = Read-Host "¿Añadir a Administradores locales? (S/N)"
                                if ($addAdmin -eq 'S') {
                                    Add-LocalGroupMember -Group "Administradores" -Member $uName
                                    Write-Status "Usuario $uName" "CREADO Y ADMIN" "Green"
                                } else {
                                    Write-Status "Usuario $uName" "CREADO" "Green"
                                }
                            }
                            catch {
                                Write-Host "   ⛔ ERROR al crear usuario: $($_.Exception.Message)" -ForegroundColor Red
                            }
                        }
                        
                        "2" {
                            $uName = Read-Host "Nombre del usuario a restablecer"
                            $newPass = Read-Host "Nueva contraseña (se mostrará en pantalla)" -AsSecureString
                            
                            try {
                                $user = Get-LocalUser -Name $uName -ErrorAction Stop
                                
                                # Restablece la contraseña
                                $user | Set-LocalUser -Password $newPass
                                
                                Write-Status "Contraseña de $uName" "RESTABLECIDA" "Green"
                            }
                            catch {
                                Write-Host "   ⛔ ERROR: Usuario '$uName' no encontrado o error de permiso." -ForegroundColor Red
                            }
                        }
                        Default {
                            Write-Host "   ❌ Opción no válida." -ForegroundColor Red
                        }
                    } 
               }
            }
            Pause-Script
        }

        # 6] RECURSOS COMPARTIDOS
        "6" {
            Write-Header "6] RECURSOS COMPARTIDOS"
            Write-Host "a] Ver carpetas compartidas locales"
            Write-Host "b] Ver unidades mapeadas"
            Write-Host "c] Test de acceso a recursos (\\servidor\share)"
            Write-Host "d] Mapear unidad de red"
            Write-Host "e] Eliminar unidades desconectadas (fantasma)"

            $sub = Read-Host "Opción"
            Switch ($sub) {
                "a" { 
                    Write-Host "`n📂 COMPARTIDOS EN ESTE PC:" -ForegroundColor Yellow
                    Get-SmbShare | ForEach-Object {
                         Write-Host "   🔹 $($_.Name) " -NoNewline -ForegroundColor Cyan
                         Write-Host "($($_.Path))" -ForegroundColor Gray
                    }
                }
                "b" { 
                    Write-Host "`n🔗 DISCOS DE RED:" -ForegroundColor Yellow
                    $mapped = Get-PSDrive -PSProvider FileSystem | Where-Object { $_.DisplayRoot -ne $null }
                    if ($mapped) {
                        foreach ($m in $mapped) {
                            Write-Host "   💽 Unidad $($m.Name): " -NoNewline -ForegroundColor Green
                            Write-Host "--> $($m.DisplayRoot)" -ForegroundColor White
                        }
                    } else { Write-Host "   (Ninguno)" -ForegroundColor Gray }
                }
                "c" { 
                    $path = Read-Host "Ruta UNC (\\servidor\carpeta)"
                    if (Test-Path $path) { Write-Status "Acceso" "EXITOSO" "Green" } else { Write-Status "Acceso" "DENEGADO/NO EXISTE" "Red" }
                }
                "d" { 
                    $path = Read-Host "Ruta (\\servidor\carpeta)"
                    $drive = Read-Host "Letra (ej: Z)"
                    New-PSDrive -Name $drive -PSProvider FileSystem -Root $path -Persist
                    Write-Host "   ✅ Unidad conectada." -ForegroundColor Green
                }
                "e" { 
                    Write-Host "`n👻 Eliminando unidades rotas..." -ForegroundColor Cyan
                    Get-PSDrive -PSProvider FileSystem | Where-Object { $_.DisplayRoot -and -not (Test-Path $_.Root) } | Remove-PSDrive
                    Write-Host "   Limpieza finalizada." -ForegroundColor Green
                }
            }
            Pause-Script
        }

        # 7] IMPRESORAS
        "7" {
            Write-Header "7] IMPRESORAS"
            Write-Host "a] Ver impresoras instaladas"
            Write-Host "b] Ver estado de impresoras"
            Write-Host "c] Limpiar cola de impresión"
            Write-Host "d] Reiniciar Spooler"

            $sub = Read-Host "Opción"
            Switch ($sub) {
                "a" { 
                    Write-Host "`n🖨️ IMPRESORAS INSTALADAS:" -ForegroundColor Yellow
                    Get-Printer | Select-Object Name, @{N='Estado';E={$_.PrinterStatus}}, @{N='Trabajos';E={$_.JobCount}}, DriverName | 
                    Format-Table -AutoSize -Wrap | Out-Host
                }
                "b" { 
                    Get-Printer | ForEach-Object {
                        $c = if ($_.PrinterStatus -eq 'Normal') { "Green" } else { "Red" }
                        Write-Host "   $($_.Name): " -NoNewline; Write-Host "[$($_.PrinterStatus)]" -ForegroundColor $c
                    }
                   }
                "c" { 
                    Write-Host "   🧹 Limpiando trabajos atascados..." -ForegroundColor Cyan
                    Get-Printer | Get-PrintJob | Remove-PrintJob -ErrorAction SilentlyContinue
                    Write-Host "   ✅ Cola limpia." -ForegroundColor Green
                }
                "d" { Restart-Service Spooler; Write-Host "   ✅ Servicio de impresión reiniciado." -ForegroundColor Green }
            }
            Pause-Script
        }

        # 8] SEGURIDAD
        "8" {
            Write-Header "8] SEGURIDAD"
            Write-Host "a] Estado Windows Defender"
            Write-Host "b] Escaneo Rápido"
            Write-Host "c] Estado BitLocker encriptacion disco"
            Write-Host "d] Estado de SmartScreen"
            Write-Host "e] Logs de seguridad recientes"

            $sub = Read-Host "Opción"
            Switch ($sub) {
                "a" { 
                    $status = Get-MpComputerStatus
                    Write-Host "`n🔒 ESTADO WINDOWS DEFENDER:" -ForegroundColor Yellow
                    [PSCustomObject]@{
                        Antivirus_Activo          = if ($status.AntivirusEnabled) { "SÍ" } else { "NO" }
                        Protección_Tiempo_Real_Activa = if ($status.RealTimeProtectionEnabled) { "SÍ" } else { "NO" }
                    } | Format-List

                    $status = Get-MpComputerStatus
                    Write-Host "`n🛡️ ESTADO DE PROTECCIÓN:" -ForegroundColor Yellow
                    
                    if ($status.AntivirusEnabled) {
                        Write-Host "   ANTIVIRUS:       " -NoNewline
                        Write-Host " [ PROTEGIDO ] " -BackgroundColor Green -ForegroundColor Black
                    } else {
                        Write-Host "   ANTIVIRUS:       " -NoNewline
                        Write-Host " [ PELIGRO ] " -BackgroundColor Red -ForegroundColor White
                    }
                }
                "b" { 
                    Write-Host "`n🕵️ Iniciando escaneo rápido..." -ForegroundColor Cyan
                    Start-MpScan -ScanType QuickScan 
                    Write-Host "   ✅ Escaneo lanzado en segundo plano." -ForegroundColor Green
                }
                "c" { 
                    Write-Host "`n🔐 ENCRIPTACIÓN DE DISCO:" -ForegroundColor Yellow
                    Get-BitLockerVolume | Select-Object MountPoint, ProtectionStatus | ForEach-Object {
                        $p = if ($_.ProtectionStatus -eq 1) { "ENCRIPTADO" } else { "DESCIFRADO" }
                        $c = if ($_.ProtectionStatus -eq 1) { "Green" } else { "Red" }
                        Write-Host "   Disco $($_.MountPoint) --> " -NoNewline
                        Write-Host "[ $p ]" -ForegroundColor $c
                    }
                }
                "d" { 
                    $ss = Get-ItemProperty "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer" -Name "SmartScreenEnabled" -ErrorAction SilentlyContinue
                    Write-Host "   SmartScreen: $($ss.SmartScreenEnabled)" -ForegroundColor Yellow
                }
                "e" { Get-EventLog -LogName Security -Newest 5 | Select-Object TimeGenerated, EventID, Message | Format-Table -AutoSize }
            }
            Pause-Script
        }

        # 9] SOFTWARE
        "9" {
            Write-Header "9] SOFTWARE INSTALADO"
            Write-Host "a] Listar software (WMI - Lento)"
            Write-Host "b] Buscar software por nombre"
            Write-Host "c] Últimos programas instalados / removidos"
            Write-Host "d] Programas de inicio (Startup)"

            $sub = Read-Host "Opción"
            Switch ($sub) {
                "a" { 
                    Write-Host "`n📦 Buscando aplicaciones (Espere un momento)..." -ForegroundColor Yellow
                    Get-WmiObject -Class Win32_Product | Select-Object Name, Version | Format-Table -AutoSize
                }
                "b" { 
                    $n = Read-Host "Nombre a buscar"
                    Get-WmiObject -Class Win32_Product | Where-Object { $_.Name -match $n } | Select-Object Name, Version | Format-Table -AutoSize
                }
                "c" { 
                    Write-Host "`n📅 POR FECHA (Aprox):" -ForegroundColor Yellow
                    Get-ItemProperty HKLM:\Software\Wow6432Node\Microsoft\Windows\CurrentVersion\Uninstall\* | Sort-Object InstallDate -Descending | Select-Object -First 10 DisplayName, InstallDate | Format-Table -AutoSize
                }

                "d" { 
                    Write-Host "`n🚀 ARRANQUE DE WINDOWS:" -ForegroundColor Yellow
                    Get-CimInstance Win32_StartupCommand | ForEach-Object {
                        Write-Host "   🔹 $($_.Name)" -ForegroundColor Cyan
                        Write-Host "      └─ $($_.Command)" -ForegroundColor DarkGray
                    }
                }
            }
            Pause-Script
        }
        
        # 10] HARDWARE
        "10" {
            Write-Header "10] HARDWARE AVANZADO"
            Write-Host "a] CPU Detallado"
            Write-Host "b] RAM Detallada"
            Write-Host "d] GPU (Requiere Nvidia-smi/AMD para detalle)"
            Write-Host "e] Batería: ciclos, porcentaje, estado"
            
            $sub = Read-Host "Opción"
            Switch ($sub) {
                "a" { 
                    Write-Host "`n🧠 CPU DETALLADO:" -ForegroundColor Yellow
                    Get-CimInstance Win32_Processor | 
                    Select-Object Name, Manufacturer, NumberOfCores, NumberOfLogicalProcessors, MaxClockSpeed | 
                    Format-List | Out-Host
                }
                "b" { 
                    Write-Host "`n📊 MEMORIA RAM:" -ForegroundColor Yellow
                    Get-CimInstance Win32_PhysicalMemory | ForEach-Object {
                        Write-Host "   Módulo: " -NoNewline
                        Write-Host "$([math]::Round($_.Capacity / 1GB, 0)) GB " -ForegroundColor Green -NoNewline
                        Write-Host "($($_.Speed) MHz)" -ForegroundColor Gray
                    }
                    Write-Host "`nINFORMACION DETALLADA:" -ForegroundColor Yellow
                    Get-CimInstance Win32_PhysicalMemory | 
                    Select-Object Manufacturer, @{N='Capacidad GB';E={[math]::Round($_.Capacity / 1GB, 2)}}, Speed, PartNumber, DeviceLocator | 
                    Format-Table -AutoSize -Wrap | Out-Host
                }
                "d" { 
                    Write-Host "`n🖼️ CONTROLADOR DE VIDEO (GPU):" -ForegroundColor Yellow
                    Get-CimInstance Win32_VideoController | 
                    Select-Object Name, DriverVersion, VideoProcessor, @{N='RAM Adaptador MB';E={[math]::Round($_.AdapterRam / 1MB, 2)}} | 
                    Format-Table -AutoSize -Wrap | Out-Host
                }
               "e" { 
                    $bat = Get-WmiObject Win32_Battery -ErrorAction SilentlyContinue
                    if ($bat) {
                        Write-Status "Carga" "$($bat.EstimatedChargeRemaining)%" "Yellow"
                        Write-Status "Estado" "$($bat.BatteryStatus)" "White"
                    } else { Write-Host "   ❌ No se detecta batería." -ForegroundColor Red }
                }
            }
            Pause-Script
        }

           # 11] INTERNET
        "11" {
            Write-Header "11] INTERNET Y NAVEGADORES"
            Write-Host "a] Borrar caché de Chrome"
            Write-Host "b] Borrar caché de Edge"
            Write-Host "c] Reset de configuraciones del navegador"
            Write-Host "d] Abrir páginas de diagnóstico"
            Write-Host "e] Ver certificados instalados (avanzado requiere pscerts)"

            $sub = Read-Host "Opción"
            Switch ($sub) {
                "a" { 
                    $p = "$env:LOCALAPPDATA\Google\Chrome\User Data\Default\Cache"
                    if (Test-Path $p) { Remove-Item "$p\*" -Recurse -Force; Write-Host "   ✅ Caché Chrome borrado." -ForegroundColor Green } else { Write-Host "   Chrome no detectado." -ForegroundColor Gray }
                }
                "b" { 
                    $p = "$env:LOCALAPPDATA\Microsoft\Edge\User Data\Default\Cache"
                    if (Test-Path $p) { Remove-Item "$p\*" -Recurse -Force; Write-Host "   ✅ Caché Edge borrado." -ForegroundColor Green }
                }
                "c" { Write-Host "   ⚠️ Abra 'chrome://settings/reset' o 'edge://settings/reset' manualmente." -ForegroundColor Yellow }
                "d" { Start-Process "https://www.speedtest.net"; Start-Process "https://fast.com" }
                "e" { Get-ChildItem Cert:\LocalMachine\My | Select-Object Subject, NotAfter, Thumbprint | Format-Table -AutoSize }
            }
            Pause-Script
        }

         # 12] AVANZADAS
        "12" {
            Write-Header "12] OPCIONES AVANZADAS DEL SCRIPT"
            Write-Host "a] Exportar log completo"
            Write-Host "b] Comprimir logs en ZIP"
            Write-Host "c] Back-up del script"
            Write-Host "d] Actualizar el script automáticamente"

            $sub = Read-Host "Opción"
            Switch ($sub) {
                "a" { 
                    $f = "$env:USERPROFILE\Desktop\DiagnosticoFull.txt"
                    Get-ComputerInfo | Out-File $f
                    Write-Host "   ✅ Info exportada a $f" -ForegroundColor Green 
                }
                "b" { 
                    $src = "$env:SystemRoot\Logs\CBS"; $dst = "$env:USERPROFILE\Desktop\Logs_CBS.zip"
                    Compress-Archive -Path $src -DestinationPath $dst -ErrorAction SilentlyContinue
                    Write-Host "   ✅ Logs comprimidos en Escritorio." -ForegroundColor Green
                }
                "c" { Copy-Item $PSCommandPath "$PSCommandPath.bak"; Write-Host "   ✅ Backup creado." -ForegroundColor Green }
                "d" { Write-Host "   (Función no implementada: Requiere URL de Git o servidor central)" -ForegroundColor Gray }
            }
            Pause-Script
        }

        "Q" {
            Write-Host "   👋 Cerrando aplicación..." -ForegroundColor Cyan
            Start-Sleep -Seconds 1
            Break
        }

        Default {
            Write-Host "   ❌ Opción no válida." -ForegroundColor Red
            Start-Sleep -Seconds 1
        }
    }
} until ($mainChoice -eq "Q" -or $mainChoice -eq "q")