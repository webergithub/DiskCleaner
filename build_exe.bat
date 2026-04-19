@echo off
REM ================================================================
REM  一键打包 DiskCleaner 为单文件 EXE（GUI 版，无控制台窗口）
REM  需要 Python 3.9+，会自动创建 .venv 并安装 pyinstaller。
REM  产物位于 dist\DiskCleaner.exe
REM ================================================================

setlocal
cd /d "%~dp0"

set "PY=py -3"
where py >nul 2>nul
if errorlevel 1 set "PY=python"

echo [1/4] 创建虚拟环境 .venv ...
if not exist .venv (
    %PY% -m venv .venv || goto :fail
)

call .venv\Scripts\activate.bat || goto :fail

echo [2/4] 安装 pyinstaller ...
python -m pip install --upgrade pip >nul
python -m pip install --upgrade pyinstaller || goto :fail

echo [3/4] 清理旧产物 ...
if exist build rmdir /s /q build
if exist dist rmdir /s /q dist
if exist DiskCleaner.spec del /q DiskCleaner.spec

echo [4/4] 打包 ...
pyinstaller ^
  --noconfirm ^
  --clean ^
  --onefile ^
  --windowed ^
  --name DiskCleaner ^
  --hidden-import disk_cleaner ^
  --uac-admin ^
  disk_cleaner_gui.py || goto :fail

echo.
echo 打包完成: %CD%\dist\DiskCleaner.exe
echo （EXE 在双击时会请求管理员权限。）
goto :eof

:fail
echo.
echo [ERROR] 打包失败。
exit /b 1
