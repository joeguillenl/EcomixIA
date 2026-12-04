# ==============================================================================
# EcoMix IA — Suite 09: ASP.NET Identity con el adaptador Brevo (BREVO-H02)
# ------------------------------------------------------------------------------
# Crea una LocalDB desechable, ejecuta alta, confirmación y restablecimiento con
# el EmailService de Identity sobre Brevo simulado y elimina la base al terminar.
# No contacta a Brevo, no lee Web.Secrets.config y no toca otras bases.
#   powershell -ExecutionPolicy Bypass -File "tests\09_Email_Brevo_Identity_Tests.ps1"
# ==============================================================================
param([string]$TargetDatabase = 'EcomixIA_BrevoH02_Test')

$ErrorActionPreference = 'Stop'
if ($TargetDatabase -notmatch '^EcomixIA_[A-Za-z0-9]+_Test$') { throw 'La base de ensayo debe seguir el patrón EcomixIA_<Nombre>_Test.' }

$baseDir = Split-Path -Parent $PSScriptRoot
$binDir = Join-Path $baseDir 'bin'
# Equivalente a los bindingRedirect de Web.config para las dependencias de bin.
[AppDomain]::CurrentDomain.add_AssemblyResolve({
    param($sender, $e)
    $name = (New-Object Reflection.AssemblyName($e.Name)).Name
    $path = Join-Path $binDir "$name.dll"
    if (Test-Path -LiteralPath $path) { return [Reflection.Assembly]::LoadFrom($path) }
    return $null
})
foreach ($dll in 'Owin.dll', 'Microsoft.Owin.dll', 'Microsoft.Owin.Security.dll', 'Newtonsoft.Json.dll', 'EntityFramework.dll',
                 'EntityFramework.SqlServer.dll', 'Microsoft.AspNet.Identity.Core.dll', 'Microsoft.AspNet.Identity.EntityFramework.dll',
                 'Microsoft.AspNet.Identity.Owin.dll', 'EcomixIA.dll') {
    [Reflection.Assembly]::LoadFrom((Join-Path $binDir $dll)) | Out-Null
}
Add-Type -AssemblyName System.Net.Http
Add-Type -ReferencedAssemblies 'System.Net.Http' -Path (Join-Path $PSScriptRoot 'BrevoMockHandler.cs')
# Contexto mínimo de Identity: crea solo el esquema de cuentas, sin migraciones de la aplicación.
Add-Type -ReferencedAssemblies @((Join-Path $binDir 'EntityFramework.dll'), (Join-Path $binDir 'Microsoft.AspNet.Identity.EntityFramework.dll'),
    (Join-Path $binDir 'Microsoft.AspNet.Identity.Core.dll'), (Join-Path $binDir 'EcomixIA.dll'), 'System.Data') -TypeDefinition @"
public class BrevoH02IdentityContext : Microsoft.AspNet.Identity.EntityFramework.IdentityDbContext<EcomixIA.Models.ApplicationUser>
{
    public BrevoH02IdentityContext(string cs) : base(cs, false)
    {
        System.Data.Entity.Database.SetInitializer<BrevoH02IdentityContext>(null);
    }
}
"@

$passed = 0
$failed = 0
function Check([string]$name, [bool]$cond, [string]$detail) {
    if ($cond) { $script:passed++; Write-Host " [PASS] $name" -ForegroundColor Green }
    else { $script:failed++; Write-Host " [FAIL] $name" -ForegroundColor Red; if ($detail) { Write-Host "        $detail" -ForegroundColor Yellow } }
}
function Await($task) { return $task.GetAwaiter().GetResult() }

$master = 'Data Source=(LocalDb)\MSSQLLocalDB;Initial Catalog=master;Integrated Security=True'
function Invoke-Master([string]$sql) {
    $c = New-Object System.Data.SqlClient.SqlConnection($master); $c.Open()
    try { $cmd = $c.CreateCommand(); $cmd.CommandText = $sql; return $cmd.ExecuteScalar() } finally { $c.Dispose() }
}

if ((Invoke-Master "SELECT COUNT(*) FROM sys.databases WHERE name = N'$TargetDatabase'") -ne 0) {
    throw "La base $TargetDatabase ya existe. Retírela manualmente antes del ensayo."
}

$apiKey = 'xkeysib-fake-0000000000000000-test'
$trace = New-Object System.IO.StringWriter
$listener = New-Object System.Diagnostics.TextWriterTraceListener($trace)
[System.Diagnostics.Trace]::Listeners.Add($listener) | Out-Null
[System.Diagnostics.Trace]::AutoFlush = $true

$cs = "Data Source=(LocalDb)\MSSQLLocalDB;Initial Catalog=$TargetDatabase;Integrated Security=True;MultipleActiveResultSets=True"
$ctx = $null
try {
    $ctx = New-Object BrevoH02IdentityContext($cs)
    $ctx.Database.Create()
    Write-Host "Base desechable $TargetDatabase creada." -ForegroundColor Gray

    $handler = New-Object BrevoMockHandler
    $client = New-Object System.Net.Http.HttpClient($handler)
    $to = 'qa.brevoh02@upt.pe'
    $sender = New-Object EcomixIA.Services.BrevoTransactionalEmailSender($client, $apiKey, 'notificaciones@ecomixia.test', 'EcoMix IA', $false, $null)

    $store = New-Object 'Microsoft.AspNet.Identity.EntityFramework.UserStore[EcomixIA.Models.ApplicationUser]'($ctx)
    $manager = New-Object EcomixIA.ApplicationUserManager($store)
    $manager.UserValidator = New-Object 'Microsoft.AspNet.Identity.UserValidator[EcomixIA.Models.ApplicationUser]'($manager)
    $manager.UserValidator.AllowOnlyAlphanumericUserNames = $false
    $manager.UserValidator.RequireUniqueEmail = $true
    $dp = (New-Object Microsoft.Owin.Security.DataProtection.DpapiDataProtectionProvider('EcomixIA-BrevoH02')).Create('ASP.NET Identity')
    $tp = New-Object 'Microsoft.AspNet.Identity.Owin.DataProtectorTokenProvider[EcomixIA.Models.ApplicationUser]'($dp)
    $tp.TokenLifespan = [TimeSpan]::FromHours(24)
    $manager.UserTokenProvider = $tp
    $manager.EmailService = New-Object EcomixIA.EmailService($sender)

    $roleStore = New-Object 'Microsoft.AspNet.Identity.EntityFramework.RoleStore[Microsoft.AspNet.Identity.EntityFramework.IdentityRole]'($ctx)
    $roles = New-Object 'Microsoft.AspNet.Identity.RoleManager[Microsoft.AspNet.Identity.EntityFramework.IdentityRole]'($roleStore)
    Await $roles.CreateAsync((New-Object Microsoft.AspNet.Identity.EntityFramework.IdentityRole('Registrado'))) | Out-Null

    $user = New-Object EcomixIA.Models.ApplicationUser
    $user.UserName = $to; $user.Email = $to
    $created = Await $manager.CreateAsync($user, 'Ensayo#H02a')
    Await $manager.AddToRoleAsync($user.Id, 'Registrado') | Out-Null
    Check 'BID-01 Alta en base aislada con rol exclusivo Registrado' ($created.Succeeded -and (@(Await $manager.GetRolesAsync($user.Id)) -join ',') -eq 'Registrado' -and -not (Await $manager.IsEmailConfirmedAsync($user.Id)))

    function Get-Link([string]$action, [string]$code, [string]$userId) {
        $f = '#code=' + [Uri]::EscapeDataString($code)
        if ($userId) { $f += '&userId=' + [Uri]::EscapeDataString($userId) }
        return [System.Web.HttpUtility]::HtmlAttributeEncode("https://localhost:44357/Account/$action$f")
    }
    function Get-CodeFromMail() {
        $html = ($handler.LastBody | ConvertFrom-Json).htmlContent
        $m = [regex]::Match($html, 'href="[^"#]+#code=([^&"]+)')
        return [Uri]::UnescapeDataString([System.Web.HttpUtility]::HtmlDecode($m.Groups[1].Value))
    }
    Add-Type -AssemblyName System.Web

    # Fallo del proveedor: la cuenta queda pendiente y sin confirmar.
    $handler.Status = [Enum]::ToObject([System.Net.HttpStatusCode], 401)
    $code = Await $manager.GenerateEmailConfirmationTokenAsync($user.Id)
    $threw = $false
    try { Await $manager.SendEmailAsync($user.Id, 'Confirma tu cuenta', "<p><a href=""$(Get-Link 'ConfirmEmail' $code $user.Id)"">Confirmar</a></p>") } catch { $threw = $true }
    Check 'BID-02 Rechazo 401 de Brevo propaga el fallo y deja la cuenta pendiente' ($threw -and -not (Await $manager.IsEmailConfirmedAsync($user.Id)) -and $handler.Calls -eq 1)

    # Reenvío aceptado y confirmación con el token recibido por el mock.
    $handler.Status = [Enum]::ToObject([System.Net.HttpStatusCode], 201)
    $code = Await $manager.GenerateEmailConfirmationTokenAsync($user.Id)
    Await $manager.SendEmailAsync($user.Id, 'Confirma tu cuenta', "<p><a href=""$(Get-Link 'ConfirmEmail' $code $user.Id)"">Confirmar</a></p>") | Out-Null
    $payload = $handler.LastBody | ConvertFrom-Json
    Check 'BID-03 Reenvío entregado a Brevo con api-key y destinatario de la cuenta' ($handler.Calls -eq 2 -and $handler.LastApiKey -eq $apiKey -and $payload.to[0].email -eq $to)
    $mailCode = Get-CodeFromMail
    $tampered = $mailCode.Substring(0, $mailCode.Length - 4) + 'AAAA'
    Check 'BID-04 Token manipulado no confirma' (-not (Await $manager.ConfirmEmailAsync($user.Id, $tampered)).Succeeded -and -not (Await $manager.IsEmailConfirmedAsync($user.Id)))
    $confirm = Await $manager.ConfirmEmailAsync($user.Id, $mailCode)
    Check 'BID-05 Token del correo confirma la cuenta' ($confirm.Succeeded -and (Await $manager.IsEmailConfirmedAsync($user.Id)))

    # Recuperación: token de un solo uso y renovación del SecurityStamp.
    $stampBefore = Await $manager.GetSecurityStampAsync($user.Id)
    $code = Await $manager.GeneratePasswordResetTokenAsync($user.Id)
    Await $manager.SendEmailAsync($user.Id, 'Restablece tu contraseña', "<p><a href=""$(Get-Link 'ResetPassword' $code)"">Restablecer</a></p>") | Out-Null
    $resetCode = Get-CodeFromMail
    $reset = Await $manager.ResetPasswordAsync($user.Id, $resetCode, 'Ensayo#H02b')
    $stampAfter = Await $manager.GetSecurityStampAsync($user.Id)
    $u = Await $manager.FindByIdAsync($user.Id)
    Check 'BID-06 Restablecimiento con el token del correo y SecurityStamp renovado' ($reset.Succeeded -and $stampBefore -ne $stampAfter -and (Await $manager.CheckPasswordAsync($u, 'Ensayo#H02b')))
    Check 'BID-07 Token de restablecimiento de un solo uso' (-not (Await $manager.ResetPasswordAsync($user.Id, $resetCode, 'Ensayo#H02c')).Succeeded)
    Check 'BID-08 Rol exclusivo conservado tras confirmar y restablecer' ((@(Await $manager.GetRolesAsync($user.Id)) -join ',') -eq 'Registrado')

    $log = $trace.ToString()
    Check 'BID-09 Trace sin clave ni tokens' ($log -match 'BrevoSender' -and $log -notmatch [regex]::Escape($apiKey) -and $log -notmatch [regex]::Escape($mailCode) -and $log -notmatch [regex]::Escape($resetCode) -and $log -notmatch 'code=')
}
finally {
    if ($ctx) { $ctx.Dispose() }
    [System.Data.SqlClient.SqlConnection]::ClearAllPools()
    if ((Invoke-Master "SELECT COUNT(*) FROM sys.databases WHERE name = N'$TargetDatabase'") -ne 0) {
        Invoke-Master "ALTER DATABASE [$TargetDatabase] SET SINGLE_USER WITH ROLLBACK IMMEDIATE; DROP DATABASE [$TargetDatabase];" | Out-Null
    }
    $remaining = Invoke-Master "SELECT COUNT(*) FROM sys.databases WHERE name = N'$TargetDatabase'"
    Write-Host "Base desechable retirada: $($remaining -eq 0)" -ForegroundColor Gray
    [System.Diagnostics.Trace]::Listeners.Remove($listener)
}

Write-Host "`nResultado BREVO-H02 Identity: $passed PASS, $failed FAIL" -ForegroundColor Cyan
if ($failed -gt 0) { exit 1 }
