param(
  [string]$FpcPath = 'fpc'
)

$ErrorActionPreference = 'Stop'

$projectRoot = Split-Path -Parent $PSScriptRoot
$buildName = 'Delphi_Thread_tests_' + [System.Guid]::NewGuid().ToString('N')
$buildRoot = Join-Path -Path ([System.IO.Path]::GetTempPath()) -ChildPath $buildName

try {
  New-Item -ItemType Directory -Path $buildRoot | Out-Null
  Push-Location $projectRoot

  & $FpcPath -Mdelphi -Sh '-Fu.\tests\shim' "-FE$buildRoot" "-FU$buildRoot" '.\tests\test_tarefa.pas'
  if ($LASTEXITCODE -ne 0) {
    exit $LASTEXITCODE
  }

  & (Join-Path $buildRoot 'test_tarefa.exe')
  exit $LASTEXITCODE
}
finally {
  if ((Get-Location).Path -eq $projectRoot) {
    Pop-Location
  }
  if (Test-Path -LiteralPath $buildRoot) {
    Remove-Item -LiteralPath $buildRoot -Recurse -Force
  }
}
