param([Parameter(Mandatory)][string]$BuildDir,[string]$RedistDir)
$root=Split-Path -Parent $PSScriptRoot
& (Join-Path $root 'nesrecomp/tools/stage_windows_runtime.ps1') -BuildDir $BuildDir -Target FaxanaduRecomp -RedistDir $RedistDir
