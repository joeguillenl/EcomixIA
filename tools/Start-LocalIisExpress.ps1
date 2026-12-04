[CmdletBinding()]
param(
    [string]$SitePath = (Split-Path -Parent $PSScriptRoot),
    [string]$StateDirectory = (Join-Path (Split-Path -Parent $PSScriptRoot) 'obj\IisExpress'),
    [ValidateRange(44300, 44399)]
    [int]$Port = 44357,
    [switch]$PassThru
)

$ErrorActionPreference = 'Stop'
$sitePath = (Resolve-Path -LiteralPath $SitePath).Path
if (-not (Test-Path -LiteralPath (Join-Path $sitePath 'Web.config') -PathType Leaf)) {
    throw 'La ruta de la aplicación debe contener Web.config.'
}

$iisDirectory = Join-Path $env:ProgramFiles 'IIS Express'
$iisExecutable = Join-Path $iisDirectory 'iisexpress.exe'
if (-not (Test-Path -LiteralPath $iisExecutable -PathType Leaf)) {
    throw 'Se requiere IIS Express instalado en Program Files.'
}

$statePath = (New-Item -ItemType Directory -Path $StateDirectory -Force).FullName
$configPath = Join-Path $statePath 'applicationhost.config'
$logPath = Join-Path $statePath 'w3c'
$template = Join-Path $iisDirectory 'config\templates\PersonalWebServer\applicationhost.config'
[xml]$config = Get-Content -LiteralPath $template -Raw
$site = $config.SelectSingleNode('/configuration/system.applicationHost/sites/site')
$site.SetAttribute('name', 'EcoMixLocal')
$site.SelectSingleNode('application/virtualDirectory').SetAttribute('physicalPath', $sitePath)
$binding = $site.SelectSingleNode('bindings/binding')
$binding.SetAttribute('protocol', 'https')
$binding.SetAttribute('bindingInformation', (':{0}:localhost' -f $Port))

$defaults = $config.SelectSingleNode('/configuration/system.applicationHost/sites/siteDefaults')
$log = $defaults.SelectSingleNode('logFile')
$log.SetAttribute('enabled', 'true')
$log.SetAttribute('directory', $logPath)
$log.SetAttribute('logExtFileFlags', 'Date,Time,Method,UriStem,HttpStatus')
$log.SetAttribute('flushByEntryCountW3CLog', '1')
$defaults.SelectSingleNode('traceFailedRequestsLogging').SetAttribute('enabled', 'false')
$config.Save($configPath)

$startInfo = [System.Diagnostics.ProcessStartInfo]::new($iisExecutable)
$startInfo.Arguments = "/config:""$configPath"" /site:EcoMixLocal /systray:false /trace:none"
$startInfo.UseShellExecute = $false
$startInfo.CreateNoWindow = $true
$startInfo.RedirectStandardOutput = $true
$startInfo.RedirectStandardError = $true
$process = [System.Diagnostics.Process]::Start($startInfo)
# La consola de IIS Express puede incluir la URL completa aunque /trace:none esté activo.
# Se descarta la consola y se conserva únicamente el registro W3C definido arriba.
$process.BeginOutputReadLine()
$process.BeginErrorReadLine()

if ($PassThru) {
    return $process
}

try {
    Write-Host "IIS Express en https://localhost:$Port/ • Registro W3C en $logPath"
    $process.WaitForExit()
    if ($process.ExitCode -ne 0) {
        throw "IIS Express terminó con código $($process.ExitCode). Comprueba el puerto y el certificado local."
    }
} finally {
    if (-not $process.HasExited) {
        Stop-Process -InputObject $process
    }
    $process.Dispose()
}
