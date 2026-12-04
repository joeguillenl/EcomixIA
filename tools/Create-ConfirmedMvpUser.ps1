# -*- coding: utf-8 -*-
# ==============================================================================
# ECOMIX IA — ALTA SEGURA DE CUENTA CONFIRMADA INICIAL PARA BOOTSTRAP MVP
# Crea una cuenta individual con correo confirmado (EmailConfirmed = 1),
# habilitada (IsEnabled = 1) y rol inicial 'Registrado' cuando el registro
# público permanece deshabilitado (correo simulado / Safety Gate).
# Luego debe ejecutarse tools/Provision-Administrator.ps1 para promover al
# primer Administrador bajo RF-52 / RF-53.
# ==============================================================================
[CmdletBinding(SupportsShouldProcess = $true)]
param(
    [Parameter(Mandatory = $true, HelpMessage = "Correo institucional o autorizado (@upt.pe, @virtual.upt.pe, @gmail.com).")]
    [string]$TargetEmail,

    [Parameter(Mandatory = $false, HelpMessage = "Contraseña segura (SecureString). Si se omite, se solicita de forma interactiva.")]
    [System.Security.SecureString]$Password,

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

# 1. Validar correo y dominio permitido (EmailDomainValidator)
if ([string]::IsNullOrWhiteSpace($TargetEmail)) {
    throw "El parámetro -TargetEmail es obligatorio."
}
$normalizedEmail = $TargetEmail.Trim().ToLowerInvariant()
if ($normalizedEmail -notmatch '^[a-zA-Z0-9.!#$%&''*+/=?^_`{|}~-]+@(upt\.pe|virtual\.upt\.pe|gmail\.com)$') {
    throw "Dominio o formato de correo no autorizado ('$normalizedEmail'). Solo se admiten @upt.pe, @virtual.upt.pe o @gmail.com."
}

# 2. Resolver cadena de conexión de forma segura sin exponer secretos
if ([string]::IsNullOrWhiteSpace($ConnectionString)) {
    if (![string]::IsNullOrWhiteSpace($AzureServer) -and ![string]::IsNullOrWhiteSpace($AzureDatabase)) {
        $cred = Read-WindowsCredential $CredentialTarget
        $ConnectionString = "Server=tcp:$AzureServer,1433;Initial Catalog=$AzureDatabase;Persist Security Info=False;User ID=$($cred[0]);Password=$($cred[1]);MultipleActiveResultSets=True;Encrypt=True;TrustServerCertificate=False;Connection Timeout=30;"
        $cred[1] = $null
    } else {
        $targetDb = if (![string]::IsNullOrWhiteSpace($env:TARGET_DATABASE)) { $env:TARGET_DATABASE.Trim() } else { "EcomixIA" }
        $ConnectionString = "Server=(LocalDb)\MSSQLLocalDB;Database=$targetDb;Integrated Security=True"
    }
}

# 3. Solicitar y validar contraseña según PasswordValidator (min 8, mayúscula, minúscula, dígito, símbolo)
if ($null -eq $Password) {
    $Password = Read-Host "Ingrese contraseña segura para '$normalizedEmail' (mín. 8 caracteres, A-Z, a-z, 0-9 y símbolo)" -AsSecureString
    $confirmPwd = Read-Host "Confirme la contraseña" -AsSecureString
    $p1 = Get-PlainTextFromSecureString $Password
    $p2 = Get-PlainTextFromSecureString $confirmPwd
    if ($p1 -cne $p2) {
        $p1 = $null; $p2 = $null
        throw "Las contraseñas ingresadas no coinciden."
    }
    $plainPassword = $p1
    $p1 = $null; $p2 = $null
} else {
    $plainPassword = Get-PlainTextFromSecureString $Password
}

if ([string]::IsNullOrEmpty($plainPassword) -or
    $plainPassword.Length -lt 8 -or
    $plainPassword -cnotmatch '[A-Z]' -or
    $plainPassword -cnotmatch '[a-z]' -or
    $plainPassword -notmatch '[0-9]' -or
    $plainPassword -notmatch '[^a-zA-Z0-9]') {
    $plainPassword = $null
    throw "La contraseña no cumple la política mínima (8+ caracteres, mayúscula, minúscula, dígito y carácter no alfanumérico)."
}

# 4. Calcular hash PBKDF2 con Microsoft.AspNet.Identity.Core
$repoRoot = Split-Path -Parent $PSScriptRoot
$identityDll = Join-Path $repoRoot "bin\Microsoft.AspNet.Identity.Core.dll"
if (!(Test-Path $identityDll)) {
    $plainPassword = $null
    throw "No se encontró '$identityDll'. Compile la solución antes de ejecutar este script."
}
Add-Type -Path $identityDll
$hasher = New-Object Microsoft.AspNet.Identity.PasswordHasher
$passwordHash = $hasher.HashPassword($plainPassword)
$plainPassword = $null

if (!$Force) {
    Write-Host "`nSe creará la cuenta confirmada y habilitada '$normalizedEmail' con rol inicial 'Registrado'." -ForegroundColor Yellow
    $confirm = Read-Host "Escriba 'CONFIRMAR' para continuar"
    if ($confirm -ne "CONFIRMAR") {
        Write-Host "Operación cancelada por el operador." -ForegroundColor Yellow
        exit 0
    }
}

if (!$PSCmdlet.ShouldProcess($normalizedEmail, "Crear cuenta inicial confirmada y auditada")) {
    return
}

$conn = New-Object System.Data.SqlClient.SqlConnection($ConnectionString)
$ConnectionString = $null
$conn.Open()
$tx = $conn.BeginTransaction("CreateMvpUserTx")
$cmd = $conn.CreateCommand()
$cmd.Transaction = $tx

try {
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

    # Evitar uso si ya existe un administrador (RF-53: nuevas cuentas después del admin deben gestionarse según el alcance autorizado)
    $cmd.CommandText = "SELECT COUNT(1) FROM [dbo].[AspNetUserRoles] WHERE [RoleId] = @adminRoleId"
    $cmd.Parameters.Clear()
    $cmd.Parameters.AddWithValue("@adminRoleId", $adminRoleId) | Out-Null
    if ([int]$cmd.ExecuteScalar() -gt 0) {
        throw "Precondición fallida (RF-53): Ya existe un Administrador asignado. Esta herramienta es exclusiva para el alta controlada previa al bootstrap inicial."
    }

    $cmd.CommandText = "SELECT COUNT(1) FROM [dbo].[AspNetUsers] WHERE LOWER([Email]) = @email OR LOWER([UserName]) = @email"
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
    $cmd.Parameters.AddWithValue("@hash", $passwordHash) | Out-Null
    $cmd.Parameters.AddWithValue("@stamp", $securityStamp) | Out-Null
    $cmd.ExecuteNonQuery() | Out-Null

    $cmd.CommandText = "INSERT INTO [dbo].[AspNetUserRoles] ([UserId], [RoleId]) VALUES (@uId, @rId)"
    $cmd.Parameters.Clear()
    $cmd.Parameters.AddWithValue("@uId", $userId) | Out-Null
    $cmd.Parameters.AddWithValue("@rId", $regRoleId) | Out-Null
    $cmd.ExecuteNonQuery() | Out-Null

    $details = "Alta segura manual de cuenta inicial confirmada (correo simulado / Safety Gate). Operador: $($env:USERNAME)@$($env:COMPUTERNAME)."
    $cmd.CommandText = @"
INSERT INTO [dbo].[AuditEvents]
([UserId], [ActorEmail], [Category], [Action], [Success], [Details], [IpAddress], [TimestampUtc])
VALUES
(@uId, @email, 'Admin', 'ManualUserProvisioning', 1, @details, '127.0.0.1', SYSUTCDATETIME())
"@
    $cmd.Parameters.Clear()
    $cmd.Parameters.AddWithValue("@uId", $userId) | Out-Null
    $cmd.Parameters.AddWithValue("@email", $normalizedEmail) | Out-Null
    $cmd.Parameters.AddWithValue("@details", $details) | Out-Null
    $cmd.ExecuteNonQuery() | Out-Null

    $tx.Commit()
    Write-Host "[ÉXITO] Cuenta '$normalizedEmail' creada (EmailConfirmed=1, IsEnabled=1, Rol=Registrado)." -ForegroundColor Green
    Write-Host "Siguiente paso: ejecutar tools\Provision-Administrator.ps1 -TargetEmail `"$normalizedEmail`" para promoverla a Administrador." -ForegroundColor Cyan
} catch {
    if ($null -ne $tx -and $null -ne $tx.Connection) {
        $tx.Rollback()
    }
    Write-Error "Error al crear la cuenta inicial: $_"
    exit 1
} finally {
    $conn.Close()
}
