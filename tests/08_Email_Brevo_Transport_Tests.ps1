# ==============================================================================
# EcoMix IA — Suite 08: Transporte de correo Brevo (BREVO-H02)
# ------------------------------------------------------------------------------
# Pruebas aisladas con un HttpMessageHandler simulado. No contacta a Brevo ni
# a Resend, no abre conexiones a bases de datos y no lee Web.Secrets.config.
# Ejecutar con Windows PowerShell 5.1 tras compilar en Debug:
#   powershell -ExecutionPolicy Bypass -File "tests\08_Email_Brevo_Transport_Tests.ps1"
# ==============================================================================

$ErrorActionPreference = 'Stop'
$baseDir = Split-Path -Parent $PSScriptRoot
$binDir = Join-Path $baseDir 'bin'

foreach ($dll in 'Newtonsoft.Json.dll', 'EntityFramework.dll', 'EntityFramework.SqlServer.dll',
                 'Microsoft.AspNet.Identity.Core.dll', 'Microsoft.AspNet.Identity.EntityFramework.dll', 'EcomixIA.dll') {
    [Reflection.Assembly]::LoadFrom((Join-Path $binDir $dll)) | Out-Null
}
Add-Type -AssemblyName System.Net.Http
Add-Type -AssemblyName System.Configuration
Add-Type -AssemblyName System.Web

Add-Type -ReferencedAssemblies 'System.Net.Http' -Path (Join-Path $PSScriptRoot 'BrevoMockHandler.cs')
$passed = 0
$failed = 0
function Check([string]$name, [bool]$cond, [string]$detail) {
    if ($cond) { $script:passed++; Write-Host " [PASS] $name" -ForegroundColor Green }
    else { $script:failed++; Write-Host " [FAIL] $name" -ForegroundColor Red; if ($detail) { Write-Host "        $detail" -ForegroundColor Yellow } }
}

$apiKey = 'xkeysib-fake-0000000000000000-test'
$token = 'TOKEN-ENSAYO-9f8e7d6c'
$from = 'notificaciones@ecomixia.test'
$to = 'qa.brevo@upt.pe'
$html = "<p>Confirma tu cuenta: <a href=""https://localhost:44357/Account/ConfirmEmail#code=$token"">enlace</a></p>"

$trace = New-Object System.IO.StringWriter
$listener = New-Object System.Diagnostics.TextWriterTraceListener($trace)
[System.Diagnostics.Trace]::Listeners.Add($listener) | Out-Null
[System.Diagnostics.Trace]::AutoFlush = $true

function New-Sender($handler, [string]$key = $apiKey, [string]$sender = $from, [Nullable[bool]]$pilot = $false, [string]$pilotRecipient = $null) {
    $client = New-Object System.Net.Http.HttpClient($handler)
    return New-Object EcomixIA.Services.BrevoTransactionalEmailSender($client, $key, $sender, 'EcoMix IA', $pilot, $pilotRecipient)
}
function Send($sender, [string]$recipient = $to) {
    return $sender.SendWithResultAsync($recipient, 'Confirma tu cuenta', $html).GetAwaiter().GetResult()
}
function New-Handler([int]$status = 201, [string]$body = $null) {
    $h = New-Object BrevoMockHandler
    $h.Status = [Enum]::ToObject([System.Net.HttpStatusCode], $status)
    if ($PSBoundParameters.ContainsKey('body')) { $h.ResponseBody = $body }
    return $h
}

Write-Host "`n--- 8.1 Contrato de la API v3 ---" -ForegroundColor DarkCyan
$h = New-Handler
$r = Send (New-Sender $h)
$json = if ($h.LastBody) { $h.LastBody | ConvertFrom-Json } else { $null }
Check 'BRV-01 POST único a https://api.brevo.com/v3/smtp/email' ($h.Calls -eq 1 -and $h.LastMethod.Method -eq 'POST' -and $h.LastUri.AbsoluteUri -eq 'https://api.brevo.com/v3/smtp/email')
Check 'BRV-02 Cabecera api-key sin Authorization Bearer' ($h.LastApiKey -eq $apiKey -and -not $h.LastHasAuthorization)
Check 'BRV-03 Accept y Content-Type JSON' ($h.LastAccept -eq 'application/json' -and $h.LastContentType -eq 'application/json')
Check 'BRV-04 Cuerpo sender/to/subject/textContent' ($json.sender.email -eq $from -and $json.sender.name -eq 'EcoMix IA' -and $json.to.Count -eq 1 -and $json.to[0].email -eq $to -and $json.subject -eq 'Confirma tu cuenta' -and $json.textContent -eq "Confirma tu cuenta: enlace:`n`nhttps://localhost:44357/Account/ConfirmEmail#code=$token") $h.LastBody
Check 'BRV-04b Sin htmlContent ni etiquetas (BREVO-H03-A2)' ($null -eq $json.htmlContent -and $json.textContent -notmatch '<|href')
Check 'BRV-05 Sin campos de Resend (from/html)' ($null -eq $json.from -and $null -eq $json.html)

Write-Host "`n--- 8.2 Aceptación ---" -ForegroundColor DarkCyan
Check 'BRV-06 HTTP 201 con messageId no GUID' ($r.Succeeded -and $r.MessageId -eq '<202612041200.123456789@smtp-relay.mailin.fr>' -and $r.ProviderName -eq 'Brevo')
$r = Send (New-Sender (New-Handler 201 '{"foo":1}'))
Check 'BRV-07 Respuesta sin messageId se rechaza' (-not $r.Succeeded -and -not $r.IsTransientError)
$r = Send (New-Sender (New-Handler 201 'no-json'))
Check 'BRV-08 Respuesta no JSON se rechaza' (-not $r.Succeeded -and -not $r.IsTransientError)
$r = Send (New-Sender (New-Handler 201 '{"messageId":"<script>alert(1)</script>"}'))
Check 'BRV-09 messageId malformado se rechaza' (-not $r.Succeeded)
$r = Send (New-Sender (New-Handler 201 ('{"messageId":"<' + ('a' * 300) + '@x>"}')))
Check 'BRV-10 messageId excesivo se rechaza' (-not $r.Succeeded)

Write-Host "`n--- 8.3 Errores del proveedor ---" -ForegroundColor DarkCyan
foreach ($case in @(@{c=400;t=$false;n='BRV-11 HTTP 400 (datos) no transitorio'},
                    @{c=401;t=$false;n='BRV-12 HTTP 401 (clave) no transitorio'},
                    @{c=403;t=$false;n='BRV-13 HTTP 403 (IP no autorizada o remitente) no transitorio'},
                    @{c=429;t=$true;n='BRV-14 HTTP 429 transitorio'},
                    @{c=500;t=$true;n='BRV-15 HTTP 500 transitorio'},
                    @{c=503;t=$true;n='BRV-16 HTTP 503 transitorio'})) {
    $h = New-Handler $case.c '{"code":"unauthorized","message":"detalle del proveedor"}'
    $r = Send (New-Sender $h)
    Check $case.n (-not $r.Succeeded -and $r.IsTransientError -eq $case.t -and $r.ErrorMessage -eq "HTTP $($case.c)" -and $h.Calls -eq 1) $r.ErrorMessage
}
$h = New-Handler 302; $h.Location = 'https://evil.example/steal'
$r = Send (New-Sender $h)
Check 'BRV-17 Redirección 302 no se sigue ni se acepta' (-not $r.Succeeded -and $h.Calls -eq 1)
$h = New-Handler; $h.Throw = 'timeout'
$r = Send (New-Sender $h)
Check 'BRV-18 Timeout transitorio con mensaje genérico' (-not $r.Succeeded -and $r.IsTransientError -and $r.ErrorMessage -eq 'No se pudo confirmar el envío de correo.')
$h = New-Handler; $h.Throw = 'network'
$r = Send (New-Sender $h)
Check 'BRV-19 Fallo de red transitorio' (-not $r.Succeeded -and $r.IsTransientError)
$shared = [EcomixIA.Services.BrevoTransactionalEmailSender].GetField('SharedClient', [Reflection.BindingFlags]'NonPublic,Static').GetValue($null)
$sharedHandler = [System.Net.Http.HttpMessageInvoker].GetField('handler', [Reflection.BindingFlags]'NonPublic,Instance').GetValue($shared)
Check 'BRV-20 Cliente compartido sin redirecciones y timeout de 12 s' (-not $sharedHandler.AllowAutoRedirect -and $shared.Timeout.TotalSeconds -eq 12)

Write-Host "`n--- 8.4 Validación previa sin llamadas ---" -ForegroundColor DarkCyan
$h = New-Handler; $r = Send (New-Sender $h) 'no-es-correo'
Check 'BRV-21 Destinatario inválido sin HTTP' (-not $r.Succeeded -and $h.Calls -eq 0)
$h = New-Handler; $r = Send (New-Sender $h '')
Check 'BRV-22 Sin clave sin HTTP' (-not $r.Succeeded -and $h.Calls -eq 0)
$h = New-Handler; $r = Send (New-Sender $h $apiKey 'remitente@brevosend.com')
Check 'BRV-23 Remitente brevosend.com rechazado' (-not $r.Succeeded -and $h.Calls -eq 0)
$h = New-Handler; $r = Send (New-Sender $h $apiKey 'onboarding@resend.dev')
Check 'BRV-24 Remitente resend.dev rechazado' (-not $r.Succeeded -and $h.Calls -eq 0)
$h = New-Handler; $r = Send (New-Sender $h $apiKey 'sin-arroba')
Check 'BRV-25 Remitente inválido rechazado' (-not $r.Succeeded -and $h.Calls -eq 0)
$h = New-Handler; $r = Send (New-Sender $h $apiKey $from $true $to) 'otro@upt.pe'
Check 'BRV-26 Piloto rechaza destinatario distinto sin HTTP' (-not $r.Succeeded -and $h.Calls -eq 0)
$h = New-Handler; $r = Send (New-Sender $h $apiKey $from $true $to) 'QA.Brevo@upt.pe'
Check 'BRV-27 Piloto admite el destinatario configurado' ($r.Succeeded -and $h.Calls -eq 1)
$h = New-Handler; $r = Send (New-Sender $h $apiKey $from $true 'demo@hotmail.com') 'demo@hotmail.com'
Check 'BRV-28 Piloto exige dominio permitido' (-not $r.Succeeded -and $h.Calls -eq 0)
$threw = $false
try { (New-Sender (New-Handler 401)).SendEmailAsync($to, 'x', $html).GetAwaiter().GetResult() } catch { $threw = $_.Exception.Message -notmatch [regex]::Escape($apiKey) }
Check 'BRV-29 SendEmailAsync lanza sin exponer la clave' $threw

Write-Host "`n--- 8.5 Registros saneados ---" -ForegroundColor DarkCyan
$log = $trace.ToString()
Check 'BRV-30 Trace sin clave, token ni cuerpo' ($log.Length -gt 0 -and $log -notmatch [regex]::Escape($apiKey) -and $log -notmatch $token -and $log -notmatch 'href' -and $log -notmatch 'detalle del proveedor' -and $log -notmatch 'evil.example')

Write-Host "`n--- 8.5b Texto plano de Identity (BREVO-H03-A2) ---" -ForegroundColor DarkCyan
$conv = [EcomixIA.Services.BrevoTransactionalEmailSender].GetMethod('ToPlainText', [Reflection.BindingFlags]'NonPublic,Static')
$idCode = 'CfDJ8+a/b==&x'
$link = 'https://localhost:44357/Account/ConfirmEmail#code=' + [Uri]::EscapeDataString($idCode) + '&userId=' + [Uri]::EscapeDataString('0f1e-2d3c')
$identityHtml = '<p>Bienvenido a EcoMix IA.</p><p>Para activar su cuenta, haga clic:</p><p><a href="' + [System.Web.HttpUtility]::HtmlAttributeEncode($link) + '">Confirmar mi cuenta</a></p><p>Este enlace es válido por 24 horas.</p>'
$plain = $conv.Invoke($null, @($identityHtml))
$urlLine = ($plain -split "`n" | Where-Object { $_ -like 'https://*' })
Check 'BRV-45 URL con fragmento íntegra tras HtmlAttributeEncode' ($urlLine -eq $link) $plain
Check 'BRV-46 Texto legible sin etiquetas y en párrafos' ($plain -match '^Bienvenido a EcoMix IA\.' -and $plain -match 'Confirmar mi cuenta:' -and $plain -match 'válido por 24 horas\.$' -and $plain -notmatch '<')
Check 'BRV-47 Cuerpo vacío produce texto vacío' ($conv.Invoke($null, @('')) -eq '')

Write-Host "`n--- 8.6 Fábrica y guardas ---" -ForegroundColor DarkCyan
# Cada caso carga un archivo de configuración temporal propio y reinicia ConfigurationManager.
$cfgFile = Join-Path ([IO.Path]::GetTempPath()) ("ecomix-brevo-h02-" + [Guid]::NewGuid().ToString('N') + '.config')
$factory = [EcomixIA.Services.TransactionalEmailSenderFactory]
$flags = [Reflection.BindingFlags]'NonPublic,Static'
function Set-Cfg([hashtable]$values) {
    $xml = '<?xml version="1.0" encoding="utf-8"?><configuration><appSettings>'
    foreach ($k in $values.Keys) { $xml += '<add key="' + [Security.SecurityElement]::Escape($k) + '" value="' + [Security.SecurityElement]::Escape($values[$k]) + '" />' }
    $xml += '</appSettings></configuration>'
    [IO.File]::WriteAllText($script:cfgFile, $xml, (New-Object Text.UTF8Encoding($false)))
    [AppDomain]::CurrentDomain.SetData('APP_CONFIG_FILE', $script:cfgFile)
    $cm = [System.Configuration.ConfigurationManager]
    $cm.GetField('s_initState', $flags).SetValue($null, 0)
    $cm.GetField('s_configSystem', $flags).SetValue($null, $null)
    $cm.Assembly.GetType('System.Configuration.ClientConfigPaths').GetField('s_current', $flags).SetValue($null, $null)
}
$brevoCfg = @{ 'EcoMix:EmailProvider' = 'Brevo'; 'EcoMix:Brevo:ApiKey' = $apiKey; 'EcoMix:Email:FromAddress' = $from }
$factory::ResetCustomSender()

Set-Cfg @{}
Check 'BRV-31 Sin proveedor se mantiene Simulated y sin envío real' ($factory.GetMethod('IsLocalSimulationConfigured', $flags).Invoke($null, @()) -and -not $factory::IsRealDeliveryConfigured())
Set-Cfg $brevoCfg
Check 'BRV-32 Provider=Brevo crea el adaptador Brevo' ($factory::CreateFromConfiguration() -is [EcomixIA.Services.BrevoTransactionalEmailSender])
Check 'BRV-33 Brevo completo habilita envío real' ($factory::IsRealDeliveryConfigured())
Set-Cfg @{ 'EcoMix:EmailProvider' = 'brevo'; 'EcoMix:Email:FromAddress' = $from }
Check 'BRV-34 Brevo sin clave mantiene el envío real cerrado' (-not $factory::IsRealDeliveryConfigured())
Set-Cfg @{ 'EcoMix:EmailProvider' = 'Brevo'; 'EcoMix:Brevo:ApiKey' = $apiKey }
Check 'BRV-35 Brevo sin remitente mantiene el envío real cerrado' (-not $factory::IsRealDeliveryConfigured())
Set-Cfg $brevoCfg
$outbox = Join-Path ([IO.Path]::GetTempPath()) ('ecomix-brevo-h02-outbox-' + [Guid]::NewGuid().ToString('N'))
$factory::SetCustomSender((New-Object EcomixIA.Services.SimulatedEmailService($outbox)))
Check 'BRV-36 Emisor simulado inyectado no cuenta como envío real' (-not $factory::IsRealDeliveryConfigured())
$factory::SetCustomSender((New-Sender (New-Handler)))
Check 'BRV-37 Emisor Brevo inyectado válido cuenta como envío real' ($factory::IsRealDeliveryConfigured())
$factory::ResetCustomSender()
Set-Cfg @{ 'EcoMix:EmailProvider' = 'HttpApi'; 'EcoMix:HttpEmail:ApiUrl' = 'https://api.resend.com/emails'; 'EcoMix:HttpEmail:ApiKey' = 're_fake_key'; 'EcoMix:Email:FromAddress' = $from }
Check 'BRV-38 Regresión Resend: HttpApi sigue creando su adaptador y habilitado' ($factory::CreateFromConfiguration() -is [EcomixIA.Services.HttpApiTransactionalEmailSender] -and $factory::IsRealDeliveryConfigured())
Set-Cfg @{ 'EcoMix:EmailProvider' = 'HttpApi'; 'EcoMix:HttpEmail:ApiUrl' = 'https://api.brevo.com/v3/smtp/email'; 'EcoMix:HttpEmail:ApiKey' = $apiKey; 'EcoMix:Email:FromAddress' = $from }
Check 'BRV-39 HttpApi apuntando a Brevo no habilita envío real' (-not $factory::IsRealDeliveryConfigured())
Set-Cfg ($brevoCfg + @{ 'EcoMix:HttpEmail:PilotMode' = 'true'; 'EcoMix:HttpEmail:PilotRecipient' = $to })
$pilotAllowed = $factory.GetMethod('IsPilotRecipientAllowed', $flags)
Check 'BRV-40 Piloto Brevo: lista de destinatarios compartida' ($pilotAllowed.Invoke($null, @($to)) -and -not $pilotAllowed.Invoke($null, @('otro@upt.pe')) -and $factory::IsRealDeliveryConfigured())

$gate = New-Object EcomixIA.Services.RegistrationSafetyGate
$azureCtx = New-Object EcomixIA.Models.ApplicationDbContext('Server=tcp:ejemplo.database.windows.net,1433;Initial Catalog=EcomixIA_Demo;User ID=x;Password=y;Encrypt=True;TrustServerCertificate=False')
$reason = $null
Set-Cfg $brevoCfg
Check 'BRV-41 Brevo configurado con flujos públicos en false: registro y recuperación cerrados' (-not $gate.IsRegistrationAllowed($azureCtx, [ref]$reason) -and -not $gate.IsPublicRecoveryAllowed($azureCtx, [ref]$reason))
Set-Cfg ($brevoCfg + @{ 'EcoMix:EnablePublicRegistration' = 'true'; 'EcoMix:EnablePublicRecovery' = 'true'; 'EcoMix:PublicAccountBaseUrl' = 'https://ecomixia.example/'; 'EcoMix:PublicAccounts:SqlServer' = 'otro.database.windows.net'; 'EcoMix:PublicAccounts:Database' = 'EcomixIA_Demo' })
Check 'BRV-42 Destino SQL distinto mantiene cerrados los flujos públicos' (-not $gate.IsRegistrationAllowed($azureCtx, [ref]$reason))
$publicCfg = $brevoCfg + @{ 'EcoMix:EnablePublicRegistration' = 'true'; 'EcoMix:EnablePublicRecovery' = 'true'; 'EcoMix:PublicAccountBaseUrl' = 'https://ecomixia.example/'; 'EcoMix:PublicAccounts:SqlServer' = 'ejemplo.database.windows.net'; 'EcoMix:PublicAccounts:Database' = 'EcomixIA_Demo' }
Set-Cfg $publicCfg
Check 'BRV-43 Guarda pública admite Brevo válido solo con todas las condiciones' ($gate.IsRegistrationAllowed($azureCtx, [ref]$reason))
$publicCfg.Remove('EcoMix:Brevo:ApiKey'); Set-Cfg $publicCfg
Check 'BRV-44 Guarda pública se cierra si falta la clave Brevo' (-not $gate.IsRegistrationAllowed($azureCtx, [ref]$reason))
$factory::ResetCustomSender()
Remove-Item -LiteralPath $cfgFile -Force -ErrorAction SilentlyContinue
Remove-Item -LiteralPath $outbox -Recurse -Force -ErrorAction SilentlyContinue

[System.Diagnostics.Trace]::Listeners.Remove($listener)
Write-Host "`nResultado BREVO-H02 transporte: $passed PASS, $failed FAIL" -ForegroundColor Cyan
if ($failed -gt 0) { exit 1 }
