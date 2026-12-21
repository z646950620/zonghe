@echo off
chcp 65001 >nul
setlocal

:: 设置项目路径
set "PROJECT_DIR=D:\python\clash-mi"

:: 检查目录是否存在
if not exist "%PROJECT_DIR%" (
    echo [错误] 目录不存在: %PROJECT_DIR%
    pause
    exit /b 1
)

:: 切换到项目目录
cd /d "%PROJECT_DIR%"

echo =========================================
echo  开始检查 clash-mi 仓库状态...
echo =========================================

:: 1. 检查是否有未提交的本地更改 (工作区或暂存区)
git status --porcelain > nul 2>&1
if %errorlevel% neq 0 (
    echo [错误] 不是有效的 Git 仓库或 Git 命令不可用。
    pause
    exit /b 1
)

for /f "delims=" %%i in ('git status --porcelain') do set "HAS_CHANGES=%%i"

if defined HAS_CHANGES (
    echo [停止] 检测到本地有未提交的更改！
    echo 请先提交或暂存本地更改后再运行此脚本。
    echo.
    git status -s
    pause
    exit /b 1
)

:: 2. 获取远程最新信息 (不合并)
echo 正在获取远程仓库最新信息...
git fetch origin

:: 3. 检查本地是否领先远程 (有未推送的提交)
:: 比较当前分支与对应的远程跟踪分支
for /f "delims=" %%b in ('git rev-parse --abbrev-ref HEAD') do set "CURRENT_BRANCH=%%b"

git rev-list --count origin/%CURRENT_BRANCH%..HEAD > temp_count.txt 2>nul
if %errorlevel% neq 0 (
    echo [警告] 无法获取远程分支 origin/%CURRENT_BRANCH% 的信息，可能远程分支不存在。
    del temp_count.txt
    pause
    exit /b 1
)

set /p LOCAL_AHEAD=<temp_count.txt
del temp_count.txt

if %LOCAL_AHEAD% gtr 0 (
    echo [停止] 检测到本地分支领先远程仓库 %LOCAL_AHEAD% 个提交！
    echo 请先将本地提交推送到远程仓库后再运行此脚本。
    pause
    exit /b 1
)

:: 4. 检查远程是否领先本地
git rev-list --count HEAD..origin/%CURRENT_BRANCH% > temp_count.txt
set /p REMOTE_AHEAD=<temp_count.txt
del temp_count.txt

if %REMOTE_AHEAD% gtr 0 (
    echo [信息] 远程仓库领先本地 %REMOTE_AHEAD% 个提交，准备拉取...
    git pull origin %CURRENT_BRANCH%
    if %errorlevel% equ 0 (
        echo [成功] 代码已成功更新到最新版本。
    ) else (
        echo [错误] 拉取过程中发生错误。
    )
) else (
    echo [提示] 本地仓库已是最新，无需拉取。
)

echo =========================================
pause