$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'

$Root = Split-Path -Parent $MyInvocation.MyCommand.Path
$Tools = "$Root\_tools"
New-Item -ItemType Directory -Force $Tools | Out-Null

# ─── Versiones ───
$GoVer       = '1.23.0'
$GlfwVer     = '3.4'
$MingwVer    = '20260602'
$MingwFile   = 'llvm-mingw-20260602-ucrt-x86_64.zip'

# ═══════════════════════════════════════
# 1. Go
# ═══════════════════════════════════════
$goDir = "$Tools\go"
if (-not (Test-Path "$goDir\bin\go.exe")) {
    Write-Host "[1/3] Go $GoVer ..."
    Remove-Item -Recurse -Force $goDir -ErrorAction SilentlyContinue
    $goUrl = "https://go.dev/dl/go" + $GoVer + ".windows-amd64.zip"
    $goZip = "$env:TEMP\go-portable.zip"
    Invoke-WebRequest -Uri $goUrl -OutFile $goZip
    Expand-Archive -Path $goZip -DestinationPath $Tools -Force
    Remove-Item $goZip
    Write-Host "       OK"
}
else {
    Write-Host "[1/3] Go ya existe"
}

# ═══════════════════════════════════════
# 2. LLVM-MinGW (clang + MinGW-w64)
# ═══════════════════════════════════════
$mingwDir = "$Tools\mingw64"
if (-not (Test-Path "$mingwDir\bin\clang.exe")) {
    Write-Host "[2/3] LLVM-MinGW $MingwVer (clang) ..."
    Remove-Item -Recurse -Force $mingwDir -ErrorAction SilentlyContinue
    $mingwUrl = "https://github.com/mstorsjo/llvm-mingw/releases/download/$MingwVer/$MingwFile"
    $mingwZip = "$env:TEMP\mingw64.zip"
    Invoke-WebRequest -Uri $mingwUrl -OutFile $mingwZip
    $extractTemp = "$env:TEMP\llvm-extract"
    Remove-Item -Recurse -Force $extractTemp -ErrorAction SilentlyContinue
    Expand-Archive -Path $mingwZip -DestinationPath $extractTemp -Force
    Remove-Item $mingwZip
    $extracted = Get-ChildItem -Directory $extractTemp | Select-Object -First 1
    Move-Item $extracted.FullName $mingwDir
    Remove-Item -Recurse -Force $extractTemp
    Write-Host "       OK"
}
else {
    Write-Host "[2/3] LLVM-MinGW ya existe"
}

# ═══════════════════════════════════════
# 3. GLFW
# ═══════════════════════════════════════
$glfwDir = "$Tools\glfw"
if (-not (Test-Path "$glfwDir\include\GLFW\glfw3.h")) {
    Write-Host "[3/3] GLFW $GlfwVer ..."
    Remove-Item -Recurse -Force $glfwDir -ErrorAction SilentlyContinue
    $glfwUrl = "https://github.com/glfw/glfw/releases/download/" + $GlfwVer + "/glfw-" + $GlfwVer + ".bin.WIN64.zip"
    $glfwZip = "$env:TEMP\glfw.zip"
    Invoke-WebRequest -Uri $glfwUrl -OutFile $glfwZip

    $extractTemp = "$env:TEMP\glfw-extract"
    Remove-Item -Recurse -Force $extractTemp -ErrorAction SilentlyContinue
    Expand-Archive -Path $glfwZip -DestinationPath $extractTemp -Force
    Remove-Item $glfwZip

    $srcDir = Get-ChildItem -Directory $extractTemp | Select-Object -First 1
    New-Item -ItemType Directory -Force "$glfwDir\include\GLFW" | Out-Null
    New-Item -ItemType Directory -Force "$glfwDir\lib-mingw-w64" | Out-Null
    Copy-Item "$($srcDir.FullName)\include\GLFW\*" "$glfwDir\include\GLFW\" -Force
    Copy-Item "$($srcDir.FullName)\lib-mingw-w64\*" "$glfwDir\lib-mingw-w64\" -Force
    Remove-Item -Recurse -Force $extractTemp

    # Compatibilidad: copiar libglfw3dll.a como libglfw3.a
    Copy-Item "$glfwDir\lib-mingw-w64\libglfw3dll.a" "$glfwDir\lib-mingw-w64\libglfw3.a" -Force

    Write-Host "       OK"
}
else {
    Write-Host "[3/3] GLFW ya existe"
}

Write-Host ''
Write-Host "Bootstrap completado."
Write-Host "Ejecuta: .\build.ps1"
