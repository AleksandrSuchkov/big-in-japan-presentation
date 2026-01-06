#!/bin/bash

# Автоматический деплой на GitHub
# Использование: ./auto-deploy.sh YOUR_USERNAME REPO_NAME [GITHUB_TOKEN]

set -e

USERNAME=${1:-""}
REPO_NAME=${2:-"big-in-japan-presentation"}
TOKEN=${3:-""}

if [ -z "$USERNAME" ]; then
    echo "❌ Использование: ./auto-deploy.sh YOUR_USERNAME [REPO_NAME] [GITHUB_TOKEN]"
    echo ""
    echo "Пример: ./auto-deploy.sh myusername big-in-japan-presentation"
    exit 1
fi

echo "🚀 Автоматический деплой на GitHub"
echo "   Username: $USERNAME"
echo "   Repository: $REPO_NAME"
echo ""

# Проверяем git
if [ ! -d ".git" ]; then
    echo "📦 Инициализируем git..."
    git init
    git add .
    git commit -m "Initial commit: Big in Japan presentation"
fi

# Устанавливаем branch на main
git branch -M main 2>/dev/null || true

# Создаем репозиторий через API, если есть токен
if [ -n "$TOKEN" ]; then
    echo "🔐 Создаем репозиторий через GitHub API..."
    RESPONSE=$(curl -s -w "\n%{http_code}" -X POST \
        -H "Authorization: token $TOKEN" \
        -H "Accept: application/vnd.github.v3+json" \
        https://api.github.com/user/repos \
        -d "{\"name\":\"$REPO_NAME\",\"public\":true,\"auto_init\":false}")
    
    HTTP_CODE=$(echo "$RESPONSE" | tail -n1)
    BODY=$(echo "$RESPONSE" | head -n-1)
    
    if [ "$HTTP_CODE" = "201" ]; then
        echo "✅ Репозиторий создан!"
    elif [ "$HTTP_CODE" = "422" ] && echo "$BODY" | grep -q "already exists"; then
        echo "⚠️  Репозиторий уже существует, продолжаем..."
    else
        echo "⚠️  Не удалось создать репозиторий автоматически (HTTP $HTTP_CODE)"
        echo "   Создайте репозиторий вручную: https://github.com/new"
        read -p "Нажмите Enter после создания репозитория..."
    fi
else
    echo "📝 Создайте репозиторий на GitHub:"
    echo "   1. Откройте: https://github.com/new"
    echo "   2. Название: $REPO_NAME"
    echo "   3. Выберите Public"
    echo "   4. НЕ добавляйте README, .gitignore или лицензию"
    read -p "   5. Нажмите Enter после создания репозитория..."
fi

# Настраиваем remote
echo ""
echo "🔗 Настраиваем remote..."
git remote remove origin 2>/dev/null || true
git remote add origin "https://github.com/$USERNAME/$REPO_NAME.git"

# Загружаем код
echo "📤 Загружаем код на GitHub..."
git push -u origin main

if [ $? -eq 0 ]; then
    echo "✅ Код успешно загружен!"
    
    # Настраиваем GitHub Pages через API, если есть токен
    if [ -n "$TOKEN" ]; then
        echo ""
        echo "🌐 Настраиваем GitHub Pages..."
        PAGES_RESPONSE=$(curl -s -w "\n%{http_code}" -X POST \
            -H "Authorization: token $TOKEN" \
            -H "Accept: application/vnd.github.v3+json" \
            https://api.github.com/repos/$USERNAME/$REPO_NAME/pages \
            -d '{"source":{"branch":"main","path":"/"}}')
        
        HTTP_CODE=$(echo "$PAGES_RESPONSE" | tail -n1)
        
        if [ "$HTTP_CODE" = "201" ] || [ "$HTTP_CODE" = "200" ]; then
            echo "✅ GitHub Pages настроен!"
        else
            echo "⚠️  Настройте GitHub Pages вручную:"
            echo "   https://github.com/$USERNAME/$REPO_NAME/settings/pages"
        fi
    else
        echo ""
        echo "🌐 Настройте GitHub Pages:"
        echo "   1. Откройте: https://github.com/$USERNAME/$REPO_NAME/settings/pages"
        echo "   2. Source: Deploy from a branch"
        echo "   3. Branch: main, Folder: / (root)"
        echo "   4. Нажмите Save"
    fi
    
    echo ""
    echo "✨ Готово! Ваш сайт будет доступен по адресу:"
    echo "   https://$USERNAME.github.io/$REPO_NAME/"
    echo ""
    echo "⏳ Подождите 1-2 минуты, пока сайт опубликуется"
else
    echo "❌ Ошибка при загрузке кода"
    exit 1
fi

