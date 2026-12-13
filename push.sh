#!/bin/bash

# 获取当前登录的 GitHub 用户名
GH_USER=$(gh api user -q .login 2>/dev/null)
if [ -z "$GH_USER" ]; then
    echo "❌ 未检测到 gh 登录状态，请先运行 'gh auth login'"
    exit 1
fi

# 交互式输入仓库名
read -p "请输入要创建的仓库名称 (英文/数字/中划线): " REPO_NAME
if [ -z "$REPO_NAME" ]; then
    echo "❌ 仓库名不能为空！"
    exit 1
fi

echo "🚀 开始处理: $REPO_NAME (所属用户: $GH_USER)"

# 1. 初始化 Git（如果还没有初始化）
if [ ! -d ".git" ]; then
    git init -q
    echo "✅ 初始化本地 Git 仓库"
fi

# 2. 检查并补充基础的 .gitignore (针对代码项目)
if [ ! -f ".gitignore" ]; then
    touch .gitignore
    echo "✅ 创建了空的 .gitignore"
fi
if ! grep -q "^build/" .gitignore; then echo "build/" >> .gitignore; fi
if ! grep -q "^\.idea/" .gitignore; then echo ".idea/" >> .gitignore; fi
if ! grep -q "^\.gradle/" .gitignore; then echo ".gradle/" >> .gitignore; fi
echo "✅ 确保 .gitignore 已包含常用忽略项"

# 3. 本地提交
git add .
git commit -m "Initial commit" -q
echo "✅ 本地代码已提交"

# 4. 创建 GitHub 远程私有仓库
echo "🌐 正在 GitHub 上创建私有仓库..."
gh repo create "$REPO_NAME" --private -y > /dev/null 2>&1
if [ $? -ne 0 ]; then
    echo "❌ 创建远程仓库失败！可能是同名仓库已存在。"
    exit 1
fi
echo "✅ 远程私有仓库创建成功: https://github.com/$GH_USER/$REPO_NAME"

# 5. 关联并推送
git branch -M main
git remote remove origin 2>/dev/null
git remote add origin "https://github.com/$GH_USER/$REPO_NAME.git"
git push -u origin main -q

if [ $? -eq 0 ]; then
    echo "🎉 完美！代码已成功推送到: https://github.com/$GH_USER/$REPO_NAME"
else
    echo "❌ 推送失败，请检查网络或权限。"
fi
