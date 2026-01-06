#!/bin/bash

# Скрипт для автоматической загрузки на GitHub и настройки GitHub Pages

echo "🚀 Начинаем деплой на GitHub..."

# Проверяем, что мы в git репозитории
if [ ! -d ".git" ]; then
    echo "❌ Git репозиторий не инициализирован!"
    exit 1
fi

# Проверяем, есть ли уже remote
if git remote | grep -q "origin"; then
    echo "✅ Remote 'origin' уже настроен"
    REMOTE_URL=$(git remote get-url origin)
    echo "   URL: $REMOTE_URL"
    
    # Извлекаем username и repo name из URL
    if [[ $REMOTE_URL =~ github.com[:/]([^/]+)/([^/]+)(\.git)?$ ]]; then
        USERNAME="${BASH_REMATCH[1]}"
        REPO_NAME="${BASH_REMATCH[2]%.git}"
        echo "   Username: $USERNAME"
        echo "   Repository: $REPO_NAME"
        
        echo ""
        echo "📤 Загружаем код на GitHub..."
        git push -u origin main
        
        if [ $? -eq 0 ]; then
            echo "✅ Код успешно загружен!"
            echo ""
            echo "🌐 Настройте GitHub Pages:"
            echo "   1. Откройте: https://github.com/$USERNAME/$REPO_NAME/settings/pages"
            echo "   2. Source: Deploy from a branch"
            echo "   3. Branch: main, Folder: / (root)"
            echo "   4. Нажмите Save"
            echo ""
            echo "⏳ Через несколько минут сайт будет доступен по адресу:"
            echo "   https://$USERNAME.github.io/$REPO_NAME/"
        else
            echo "❌ Ошибка при загрузке кода"
            exit 1
        fi
    else
        echo "⚠️  Не удалось определить username и repo из URL"
        echo "   Выполните вручную: git push -u origin main"
    fi
else
    echo "📝 Remote 'origin' не настроен"
    echo ""
    echo "Для автоматической настройки нужен GitHub Personal Access Token"
    echo ""
    read -p "Введите ваш GitHub username: " USERNAME
    read -p "Введите название репозитория: " REPO_NAME
    read -p "Введите GitHub Personal Access Token (или нажмите Enter для ручной настройки): " TOKEN
    
    if [ -z "$TOKEN" ]; then
        echo ""
        echo "🔧 Ручная настройка:"
        echo "   1. Создайте репозиторий на GitHub: https://github.com/new"
        echo "   2. Название: $REPO_NAME"
        echo "   3. Выберите Public"
        echo "   4. НЕ добавляйте README, .gitignore или лицензию"
        echo "   5. После создания выполните:"
        echo "      git remote add origin https://github.com/$USERNAME/$REPO_NAME.git"
        echo "      git push -u origin main"
        echo "   6. Затем настройте GitHub Pages в Settings → Pages"
    else
        echo ""
        echo "🔐 Создаем репозиторий на GitHub через API..."
        
        # Создаем репозиторий через GitHub API
        RESPONSE=$(curl -s -X POST \
            -H "Authorization: token $TOKEN" \
            -H "Accept: application/vnd.github.v3+json" \
            https://api.github.com/user/repos \
            -d "{\"name\":\"$REPO_NAME\",\"public\":true}")
        
        if echo "$RESPONSE" | grep -q "already exists"; then
            echo "⚠️  Репозиторий уже существует"
        elif echo "$RESPONSE" | grep -q "Bad credentials"; then
            echo "❌ Неверный токен. Используйте ручную настройку."
            exit 1
        elif echo "$RESPONSE" | grep -q "\"id\""; then
            echo "✅ Репозиторий создан!"
        else
            echo "⚠️  Не удалось создать репозиторий автоматически"
            echo "   Ответ API: $RESPONSE"
            echo "   Используйте ручную настройку"
            exit 1
        fi
        
        echo ""
        echo "🔗 Настраиваем remote..."
        git remote add origin "https://github.com/$USERNAME/$REPO_NAME.git" 2>/dev/null || \
        git remote set-url origin "https://github.com/$USERNAME/$REPO_NAME.git"
        
        echo "📤 Загружаем код..."
        git push -u origin main
        
        if [ $? -eq 0 ]; then
            echo "✅ Код успешно загружен!"
            echo ""
            echo "🌐 Настраиваем GitHub Pages через API..."
            
            # Настраиваем GitHub Pages через API
            PAGES_RESPONSE=$(curl -s -X POST \
                -H "Authorization: token $TOKEN" \
                -H "Accept: application/vnd.github.v3+json" \
                https://api.github.com/repos/$USERNAME/$REPO_NAME/pages \
                -d '{"source":{"branch":"main","path":"/"}}')
            
            if echo "$PAGES_RESPONSE" | grep -q "\"url\""; then
                echo "✅ GitHub Pages настроен!"
                SITE_URL=$(echo "$PAGES_RESPONSE" | grep -o '"url":"[^"]*' | cut -d'"' -f4)
                echo ""
                echo "🌐 Ваш сайт будет доступен по адресу:"
                echo "   https://$USERNAME.github.io/$REPO_NAME/"
                echo ""
                echo "⏳ Подождите 1-2 минуты, пока сайт опубликуется"
            else
                echo "⚠️  GitHub Pages нужно настроить вручную:"
                echo "   https://github.com/$USERNAME/$REPO_NAME/settings/pages"
                echo "   Source: Deploy from a branch"
                echo "   Branch: main, Folder: / (root)"
            fi
        fi
    fi
fi

echo ""
echo "✨ Готово!"

