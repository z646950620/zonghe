@echo off
chcp 65001 >nul
setlocal

set "REPO_DIR=D:\python\youdaonote-pull-bendi"
set "BRANCH=main"

cd /d "%REPO_DIR%"
if errorlevel 1 (
    echo [错误] 项目目录不存在：%REPO_DIR%
    pause
    exit /b 1
)

echo ==============================
echo   一键提交并推送到 GitHub
echo   项目：%REPO_DIR%
echo   分支：%BRANCH%
echo ==============================
echo.

echo [1/4] 查看当前改动
git status
echo.

echo [2/4] 添加全部改动
git add .

echo [3/4] 请输入提交说明
set "msg="
set /p msg=提交说明：
if "%msg%"=="" (
    echo [错误] 提交说明不能为空，已取消。
    pause
    exit /b 1
)

git commit -m "%msg%"
if errorlevel 1 (
    echo [提示] 没有可提交的改动，或提交失败。
    pause
    exit /b 1
)

echo [4/4] 推送到远程分支：%BRANCH%
git push origin %BRANCH%
if errorlevel 1 (
    echo [错误] 推送失败，可能是远程有更新、分支名不对或权限问题。
    pause
    exit /b 1
)

echo.
echo 推送完成：%msg%
echo 10 秒后自动关闭...
timeout /t 10 /nobreak >nul
exit /b 0