#!/bin/bash

# Быстрый деплой - требует только GitHub username

echo "🚀 Быстрый деплой на GitHub"
echo ""

# Проверяем, что мы в git репозитории
if [ ! -d ".git" ]; then
    git init
    git add .
    git commit -m "Initial commit: Big in Japan presentation"
fi

git branch -M main 2>/dev/null || true

# Спрашиваем username
if [ -z "$1" ]; then
    read -p "Введите ваш GitHub username: " GITHUB_USERNAME
else
    GITHUB_USERNAME=$1
fi

REPO_NAME="big-in-japan-presentation"

echo ""
echo "📝 Создайте репозиторий на GitHub:"
echo "   1. Откройте: https://github.com/new"
echo "   2. Название: $REPO_NAME"
echo "   3. Выберите Public"
echo "   4. НЕ добавляйте README, .gitignore или лицензию"
echo "   5. Нажмите 'Create repository'"
echo ""
read -p "Нажмите Enter после создания репозитория..."

# Настраиваем remote и пушим
echo ""
echo "🔗 Настраиваем подключение..."
git remote remove origin 2>/dev/null || true
git remote add origin "https://github.com/$GITHUB_USERNAME/$REPO_NAME.git"

echo "📤 Загружаем код..."
git push -u origin main

if [ $? -eq 0 ]; then
    echo ""
    echo "✅ Код загружен!"
    echo ""
    echo "🌐 Настройте GitHub Pages:"
    echo "   1. Откройте: https://github.com/$GITHUB_USERNAME/$REPO_NAME/settings/pages"
    echo "   2. Source: Deploy from a branch"
    echo "   3. Branch: main, Folder: / (root)"
    echo "   4. Нажмите Save"
    echo ""
    echo "✨ Через 1-2 минуты сайт будет доступен:"
    echo "   https://$GITHUB_USERNAME.github.io/$REPO_NAME/"
else
    echo "❌ Ошибка. Проверьте, что репозиторий создан и у вас есть доступ."
fi

