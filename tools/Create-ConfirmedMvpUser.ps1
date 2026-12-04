# -*- coding: utf-8 -*-
# ==============================================================================
# ECOMIX IA — ALTA OPERATIVA DE CUENTAS CONFIRMADAS
# El modo inicial crea la cuenta previa al bootstrap bajo RF-52 / RF-53.
# El modo -DemoEmails crea dos cuentas Registrado en una sola transacción
# después del bootstrap. Requiere confirmar la base de destino.
# ==============================================================================
[CmdletBinding(SupportsShouldProcess = $true, DefaultParameterSetName = "Initial")]
param(
    [Parameter(Mandatory = $true, ParameterSetName = "Initial", HelpMessage = "Correo institucional o autorizado (@upt.pe, @virtual.upt.pe, @gmail.com).")]
    [string]$TargetEmail,

    [Parameter(ParameterSetName = "Initial", HelpMessage = "Contraseña segura (SecureString). Si se omite, se solicita de forma interactiva.")]
    [System.Security.SecureString]$Password,

    [Parameter(Mandatory = $true, ParameterSetName = "Demo")]
    [ValidateCount(2, 2)]
    [string[]]$DemoEmails,

    [Parameter(ParameterSetName = "Demo")]
    [ValidateCount(2, 2)]
    [System.Security.SecureString[]]$DemoPasswords,

    [Parameter(Mandatory = $true, ParameterSetName = "Demo")]
    [ValidateNotNullOrEmpty()]
    [string]$ExpectedDatabase,

    [Parameter(Mandatory = $false, HelpMessage = "Cadena de conexión explícita a SQL Server / Azure SQL.")]
    [string]$ConnectionString,

    [Parameter(Mandatory = $false, HelpMessage = "Servidor Azure SQL (ej. ecomixia-caneast.database.windows.net).")]
    [string]$AzureServer,

    [Parameter(Mandatory = $false, HelpMessage = "Base de datos Azure SQL (ej. ecomixia-canadaeast).")]
    [string]$AzureDatabase,

    [Parameter(Mandatory = $false, HelpMessage = "Entrada del Administrador de Credenciales de Windows para Azure SQL.")]
    [string]$CredentialTarget = "ecomixia-azure-sql-mvc-canadaeast",

    [Parameter(Mandatory = $false, HelpMessage = "Confirmación explícita para ejecución no interactiva.")]
    [switch]$Force
)

$ErrorActionPreference = "Stop"

function Get-PlainTextFromSecureString([System.Security.SecureString]$sec) {
    $bstr = [System.Runtime.InteropServices.Marshal]::SecureStringToBSTR($sec)
    try {
        return [System.Runtime.InteropServices.Marshal]::PtrToStringBSTR($bstr)
    } finally {
        [System.Runtime.InteropServices.Marshal]::ZeroFreeBSTR($bstr)
    }
}

function Read-WindowsCredential([string]$target) {
    Add-Type -TypeDefinition @"
using System;
using System.Runtime.InteropServices;

public static class EcoMixCredReader {
    [StructLayout(LayoutKind.Sequential, CharSet = CharSet.Unicode)]
    private struct CREDENTIAL {
        public uint Flags;
        public uint Type;
        public string TargetName;
        public string Comment;
        public System.Runtime.InteropServices.ComTypes.FILETIME LastWritten;
        public uint CredentialBlobSize;
        public IntPtr CredentialBlob;
        public uint Persist;
        public uint AttributeCount;
        public IntPtr Attributes;
        public string TargetAlias;
        public string UserName;
    }

    [DllImport("Advapi32.dll", EntryPoint = "CredReadW", CharSet = CharSet.Unicode, SetLastError = true)]
    private static extern bool CredRead(string target, uint type, int reservedFlag, out IntPtr credentialPtr);

    [DllImport("Advapi32.dll", EntryPoint = "CredFree", SetLastError = true)]
    private static extern bool CredFree(IntPtr buffer);

    public static string[] Read(string targetName) {
        IntPtr ptr;
        if (!CredRead(targetName, 1, 0, out ptr)) {
            throw new InvalidOperationException("No se encontró la credencial en Windows Credential Manager: " + targetName);
        }
        try {
            var cred = Marshal.PtrToStructure<CREDENTIAL>(ptr);
            string secret = Marshal.PtrToStringUni(cred.CredentialBlob, (int)cred.CredentialBlobSize / 2);
            return new string[] { cred.UserName, secret };
        } finally {
            CredFree(ptr);
        }
    }
}
"@ -ErrorAction SilentlyContinue | Out-Null
    return [EcoMixCredReader]::Read($target)
}

$isDemo = $PSCmdlet.ParameterSetName -eq "Demo"
$targetEmails = if ($isDemo) { $DemoEmails } else { @($TargetEmail) }
$passwords = @(if ($isDemo) { $DemoPasswords } else { $Password })
if ($isDemo -and $PSBoundParameters.ContainsKey("DemoPasswords") -and @($DemoPasswords | Where-Object { $null -eq $_ }).Count -gt 0) {
    throw "Indique ambas contraseñas de demostración o deje que el script las solicite."
}
$normalizedEmails = @(foreach ($email in $targetEmails) {
    $normalizedEmail = ([string]$email).Trim().ToLowerInvariant()
    if ($normalizedEmail.Length -gt 256 -or $normalizedEmail -notmatch '^[a-zA-Z0-9.!#$%&''*+/=?^_`{|}~-]+@(upt\.pe|virtual\.upt\.pe|gmail\.com)$') {
        throw "Dominio o formato de correo no autorizado. Solo se admiten @upt.pe, @virtual.upt.pe o @gmail.com."
    }
    $normalizedEmail
})
if ($isDemo -and $normalizedEmails[0] -eq $normalizedEmails[1]) {
    throw "Las dos direcciones de demostración deben ser distintas tras normalizarlas."
}

$hasConnection = ![string]::IsNullOrWhiteSpace($ConnectionString)
$hasAzureTarget = ![string]::IsNullOrWhiteSpace($AzureServer) -and ![string]::IsNullOrWhiteSpace($AzureDatabase)
if ($isDemo -and ($hasConnection -eq $hasAzureTarget)) {
    throw "Para demostración indique una cadena explícita o el servidor y la base de Azure."
}
if ($hasConnection) {
    $target = [System.Data.SqlClient.SqlConnectionStringBuilder]::new($ConnectionString)
    if ($isDemo -and ($target.InitialCatalog -ne $ExpectedDatabase -or [string]::IsNullOrWhiteSpace($target.DataSource) -or $target.AttachDBFilename)) {
        throw "La cadena de conexión no declara el servidor y la base de demostración esperados."
    }
    $targetDescription = "$($target.DataSource) / $($target.InitialCatalog)"
} elseif ($hasAzureTarget) {
    if ($isDemo -and $AzureDatabase -ne $ExpectedDatabase) {
        throw "La base de Azure no coincide con la base de demostración esperada."
    }
    $targetDescription = "$AzureServer / $AzureDatabase"
} else {
    $targetDb = if (![string]::IsNullOrWhiteSpace($env:TARGET_DATABASE)) { $env:TARGET_DATABASE.Trim() } else { "EcomixIA" }
    $targetDescription = "(LocalDb)\MSSQLLocalDB / $targetDb"
    $ConnectionString = "Server=(LocalDb)\MSSQLLocalDB;Database=$targetDb;Integrated Security=True"
}

$action = if ($isDemo) { "Crear dos cuentas confirmadas y auditadas de demostración" } else { "Crear cuenta inicial confirmada y auditada" }
$accounts = $normalizedEmails -join ", "
if (!$PSCmdlet.ShouldProcess("$targetDescription [$accounts]", $action)) {
    return
}
if (!$Force) {
    $confirm = Read-Host "$action con rol Registrado en $targetDescription [$accounts]. Escriba CONFIRMAR para continuar"
    if ($confirm -ne "CONFIRMAR") {
        Write-Host "Operación cancelada por el operador." -ForegroundColor Yellow
        return
    }
}

# Usar el validador y el hasher de Identity con la política de ApplicationUserManager.
$repoRoot = Split-Path -Parent $PSScriptRoot
$identityDll = Join-Path $repoRoot "bin\Microsoft.AspNet.Identity.Core.dll"
if (!(Test-Path $identityDll)) {
    throw "No se encontró '$identityDll'. Compile la solución antes de ejecutar este script."
}
Add-Type -Path $identityDll
$hasher = New-Object Microsoft.AspNet.Identity.PasswordHasher
$validator = New-Object Microsoft.AspNet.Identity.PasswordValidator -Property @{
    RequiredLength = 8
    RequireNonLetterOrDigit = $true
    RequireDigit = $true
    RequireLowercase = $true
    RequireUppercase = $true
}
$passwordHashes = @(for ($index = 0; $index -lt $normalizedEmails.Count; $index++) {
    $securePassword = $passwords[$index]
    try {
        if ($null -eq $securePassword) {
            $securePassword = Read-Host "Ingrese contraseña segura para '$($normalizedEmails[$index])'" -AsSecureString
            $confirmPassword = Get-PlainTextFromSecureString (Read-Host "Confirme la contraseña" -AsSecureString)
        }
        $plainPassword = Get-PlainTextFromSecureString $securePassword
        if ($null -ne $confirmPassword -and $plainPassword -cne $confirmPassword) {
            throw "Las contraseñas ingresadas no coinciden."
        }
        if (!$validator.ValidateAsync($plainPassword).GetAwaiter().GetResult().Succeeded) {
            throw "La contraseña no cumple la política mínima de ASP.NET Identity (8+ caracteres, mayúscula, minúscula, dígito y símbolo)."
        }
        $hasher.HashPassword($plainPassword)
    } finally {
        $plainPassword = $null
        $confirmPassword = $null
    }
})

if (!$hasConnection -and $hasAzureTarget) {
    $cred = Read-WindowsCredential $CredentialTarget
    $target = [System.Data.SqlClient.SqlConnectionStringBuilder]::new()
    $target["Data Source"] = "tcp:$AzureServer,1433"
    $target["Initial Catalog"] = $AzureDatabase
    $target["User ID"] = $cred[0]
    $target["Password"] = $cred[1]
    $target["Encrypt"] = $true
    $target["TrustServerCertificate"] = $false
    $target["Connect Timeout"] = 30
    $ConnectionString = $target.ToString()
    $target.Clear()
    $cred[1] = $null
}

$conn = New-Object System.Data.SqlClient.SqlConnection($ConnectionString)
$ConnectionString = $null
$tx = $null
$cmd = $null
try {
    $conn.Open()
    if ($isDemo -and $conn.Database -ne $ExpectedDatabase) {
        throw "La base SQL conectada no coincide con la base de demostración esperada."
    }
    $tx = $conn.BeginTransaction("CreateMvpUserTx")
    $cmd = $conn.CreateCommand()
    $cmd.Transaction = $tx
    $cmd.CommandText = @"
DECLARE @res INT;
EXEC @res = sp_getapplock @Resource = 'EcoMix_Initial_User_Creation_Lock', @LockMode = 'Exclusive', @LockOwner = 'Transaction', @LockTimeout = 10000;
SELECT @res;
"@
    $lockRes = [int]$cmd.ExecuteScalar()
    if ($lockRes -lt 0) {
        throw "No se pudo adquirir el bloqueo exclusivo (sp_getapplock: $lockRes)."
    }

    $cmd.CommandText = "SELECT TOP 1 [Id] FROM [dbo].[AspNetRoles] WHERE [Name] = 'Registrado'"
    $regRoleId = $cmd.ExecuteScalar()
    if ($null -eq $regRoleId) {
        throw "Precondición fallida: El rol 'Registrado' no existe en AspNetRoles."
    }

    $cmd.CommandText = "SELECT TOP 1 [Id] FROM [dbo].[AspNetRoles] WHERE [Name] = 'Administrador'"
    $adminRoleId = $cmd.ExecuteScalar()
    if ($null -eq $adminRoleId) {
        throw "Precondición fallida: El rol 'Administrador' no existe en AspNetRoles."
    }

    if ($isDemo) {
        $cmd.CommandText = @"
SELECT COUNT(1)
FROM dbo.AspNetUserRoles ur
JOIN dbo.AspNetUsers u ON u.Id = ur.UserId
WHERE ur.RoleId = @adminRoleId AND u.IsEnabled = 1 AND u.EmailConfirmed = 1
"@
    } else {
        $cmd.CommandText = "SELECT COUNT(1) FROM [dbo].[AspNetUserRoles] WHERE [RoleId] = @adminRoleId"
    }
    $cmd.Parameters.AddWithValue("@adminRoleId", $adminRoleId) | Out-Null
    $adminCount = [int]$cmd.ExecuteScalar()
    if ($isDemo -and $adminCount -eq 0) {
        throw "El alta de demostración requiere un administrador confirmado y habilitado."
    }
    if (!$isDemo -and $adminCount -gt 0) {
        throw "Precondición fallida (RF-53): Ya existe un Administrador asignado. Esta herramienta es exclusiva para el alta controlada previa al bootstrap inicial."
    }

    $auditAction = if ($isDemo) { "ManualDemoUserProvisioning" } else { "ManualUserProvisioning" }
    $details = "$action. Operador: $($env:USERNAME)@$($env:COMPUTERNAME)."
    for ($index = 0; $index -lt $normalizedEmails.Count; $index++) {
        $normalizedEmail = $normalizedEmails[$index]
        $cmd.CommandText = "SELECT COUNT(1) FROM [dbo].[AspNetUsers] WITH (UPDLOCK, HOLDLOCK) WHERE LOWER([Email]) = @email OR LOWER([UserName]) = @email"
        $cmd.Parameters.Clear()
        $cmd.Parameters.AddWithValue("@email", $normalizedEmail) | Out-Null
        if ([int]$cmd.ExecuteScalar() -gt 0) {
            throw "Ya existe un usuario registrado con el correo '$normalizedEmail'."
        }

        $userId = [Guid]::NewGuid().ToString()
        $securityStamp = [Guid]::NewGuid().ToString()

        $cmd.CommandText = @"
INSERT INTO [dbo].[AspNetUsers]
([Id], [Email], [EmailConfirmed], [PasswordHash], [SecurityStamp], [PhoneNumber], [PhoneNumberConfirmed], [TwoFactorEnabled], [LockoutEndDateUtc], [LockoutEnabled], [AccessFailedCount], [UserName], [IsEnabled])
VALUES
(@id, @email, 1, @hash, @stamp, NULL, 0, 0, NULL, 1, 0, @email, 1)
"@
        $cmd.Parameters.Clear()
        $cmd.Parameters.AddWithValue("@id", $userId) | Out-Null
        $cmd.Parameters.AddWithValue("@email", $normalizedEmail) | Out-Null
        $cmd.Parameters.AddWithValue("@hash", $passwordHashes[$index]) | Out-Null
        $cmd.Parameters.AddWithValue("@stamp", $securityStamp) | Out-Null
        $cmd.ExecuteNonQuery() | Out-Null

        $cmd.CommandText = "INSERT INTO [dbo].[AspNetUserRoles] ([UserId], [RoleId]) VALUES (@uId, @rId)"
        $cmd.Parameters.Clear()
        $cmd.Parameters.AddWithValue("@uId", $userId) | Out-Null
        $cmd.Parameters.AddWithValue("@rId", $regRoleId) | Out-Null
        $cmd.ExecuteNonQuery() | Out-Null

        $cmd.CommandText = @"
INSERT INTO [dbo].[AuditEvents]
([UserId], [ActorEmail], [Category], [Action], [Success], [Details], [IpAddress], [TimestampUtc])
VALUES
(@uId, @email, 'Admin', @action, 1, @details, '127.0.0.1', SYSUTCDATETIME())
"@
        $cmd.Parameters.Clear()
        $cmd.Parameters.AddWithValue("@uId", $userId) | Out-Null
        $cmd.Parameters.AddWithValue("@email", $normalizedEmail) | Out-Null
        $cmd.Parameters.AddWithValue("@action", $auditAction) | Out-Null
        $cmd.Parameters.AddWithValue("@details", $details) | Out-Null
        $cmd.ExecuteNonQuery() | Out-Null
    }

    $tx.Commit()
    Write-Host "[ÉXITO] Alta confirmada y habilitada con rol Registrado: $accounts." -ForegroundColor Green
    if (!$isDemo) {
        Write-Host "Siguiente paso: ejecutar tools\Provision-Administrator.ps1 -TargetEmail `"$accounts`" para promoverla a Administrador." -ForegroundColor Cyan
    }
} catch {
    if ($null -ne $tx -and $null -ne $tx.Connection) {
        $tx.Rollback()
    }
    throw
} finally {
    if ($cmd) { $cmd.Dispose() }
    if ($tx) { $tx.Dispose() }
    $conn.Dispose()
}
