$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'

$Root    = Split-Path -Parent $MyInvocation.MyCommand.Path
$Tools   = "$Root\_tools"
$goDir   = "$Tools\go"
$mingwDir = "$Tools\mingw64"
$glfwDir = "$Tools\glfw"
$gopath   = "$Tools\gopath"
$outDir   = "$Root\bin"

# ─── Verificar bootstrap ───
$missing = @()
if (-not (Test-Path "$goDir\bin\go.exe"))    { $missing += "_tools\go\bin\go.exe" }
if (-not (Test-Path "$mingwDir\bin\clang.exe")) { $missing += "_tools\mingw64\bin\clang.exe" }
if (-not (Test-Path "$glfwDir\include\GLFW\glfw3.h")) { $missing += "_tools\glfw\include\GLFW\glfw3.h" }
if ($missing.Count -gt 0) {
    Write-Host "Herramientas no encontradas:"
    $missing | ForEach-Object { Write-Host "  $_" }
    Write-Host "Ejecuta: .\bootstrap.ps1"
    exit 1
}

# ─── Entorno local ───
$env:GOROOT       = $goDir
$env:GOPATH       = $gopath
$env:GOTOOLCHAIN  = 'local'
$env:CC           = 'clang'
$env:PATH         = "$goDir\bin;$mingwDir\bin;$env:PATH"
$env:CGO_ENABLED  = '1'
$env:CGO_CFLAGS  = "-I$glfwDir\include"
$env:CGO_LDFLAGS = "-L$glfwDir\lib-mingw-w64 -lglfw3dll -lgdi32"
$env:GOMODCACHE  = "$gopath\pkg\mod"

New-Item -ItemType Directory -Force $gopath | Out-Null
New-Item -ItemType Directory -Force $outDir | Out-Null

# ─── Resolver dependencias ───
Write-Host "[1/2] go mod tidy ..."
go mod tidy
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }

# ─── Compilar ───
Write-Host "[2/2] go build ..."
go build -p 1 -o "$outDir\meshview.exe" .\cmd\meshview\
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }

# ─── Copiar DLL ───
Copy-Item "$glfwDir\lib-mingw-w64\glfw3.dll" $outDir -Force

Write-Host ''
Write-Host "Compilado: $outDir\meshview.exe"
