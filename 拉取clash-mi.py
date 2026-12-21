import os
import subprocess
import sys

# 设置项目路径
PROJECT_DIR = r"D:\python\clash-mi"


def run_git_command(args, capture_output=True):
    """执行 Git 命令并返回结果"""
    try:
        # 使用 shell=False 提高安全性，避免命令注入
        result = subprocess.run(
            ["git"] + args,
            cwd=PROJECT_DIR,
            capture_output=capture_output,
            text=True,
            encoding="utf-8",
            check=True
        )
        return result.stdout.strip()
    except subprocess.CalledProcessError as e:
        print(f"[错误] 执行 Git 命令失败: {' '.join(args)}")
        print(f"错误信息: {e.stderr.strip()}")
        return None


def main():
    # 1. 检查目录是否存在
    if not os.path.exists(PROJECT_DIR):
        print(f"[错误] 目录不存在: {PROJECT_DIR}")
        return

    print("=" * 45)
    print("开始检查 clash-mi 仓库状态...")
    print("=" * 45)

    # 2. 检查是否为有效的 Git 仓库
    if not os.path.exists(os.path.join(PROJECT_DIR, ".git")):
        print("[错误] 该目录不是有效的 Git 仓库 (未找到 .git 文件夹)。")
        return

    # 3. 检查是否有未提交的本地更改 (工作区或暂存区)
    status_output = run_git_command(["status", "--porcelain"])
    if status_output is None:
        return

    if status_output:
        print("[停止] 检测到本地有未提交的更改！")
        print("请先提交或暂存本地更改后再运行此脚本。")
        print("-" * 45)
        print(status_output)
        print("-" * 45)
        return

    # 4. 获取远程最新信息 (不合并)
    print("正在获取远程仓库最新信息 (git fetch)...")
    if run_git_command(["fetch", "origin"]) is None:
        return

    # 5. 获取当前分支名
    current_branch = run_git_command(["rev-parse", "--abbrev-ref", "HEAD"])
    if not current_branch:
        print("[错误] 无法获取当前分支名称。")
        return

    # 检查远程分支是否存在
    remote_branches = run_git_command(["branch", "-r"])
    if remote_branches is None:
        return

    if f"origin/{current_branch}" not in remote_branches:
        print(f"[警告] 远程分支 origin/{current_branch} 不存在，无法比较。")
        return

    # 6. 检查本地是否领先远程 (有未推送的提交)
    local_ahead_str = run_git_command(["rev-list", "--count", f"origin/{current_branch}..HEAD"])
    if local_ahead_str is None:
        return

    local_ahead = int(local_ahead_str)

    if local_ahead > 0:
        print(f"[停止] 检测到本地分支领先远程仓库 {local_ahead} 个提交！")
        print("请先将本地提交推送到远程仓库后再运行此脚本。")
        return

    # 7. 检查远程是否领先本地
    remote_ahead_str = run_git_command(["rev-list", "--count", f"HEAD..origin/{current_branch}"])
    if remote_ahead_str is None:
        return

    remote_ahead = int(remote_ahead_str)

    if remote_ahead > 0:
        print(f"[信息] 远程仓库领先本地 {remote_ahead} 个提交，准备拉取...")
        if run_git_command(["pull", "origin", current_branch], capture_output=False) is not None:
            print("[成功] 代码已成功更新到最新版本。")
    else:
        print("[提示] 本地仓库已是最新，无需拉取。")

    print("=" * 45)


if __name__ == "__main__":
    try:
        main()
    except KeyboardInterrupt:
        print("\n[中断] 用户取消了操作。")
    except Exception as e:
        print(f"\n[系统错误] 发生未预期的异常: {e}")
    finally:
        # 模拟 bat 脚本的 pause 效果，防止双击运行时窗口闪退
        input("\n按回车键退出...")