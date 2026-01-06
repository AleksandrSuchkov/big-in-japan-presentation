# Big in Japan - Urban Tour Presentation

Презентация тура по Японии "Big in Japan 2.0 - Urban Tour"

## Как загрузить на GitHub и опубликовать

### 1. Создайте репозиторий на GitHub

1. Перейдите на https://github.com/new
2. Название репозитория: `big-in-japan-presentation` (или другое)
3. Выберите **Public**
4. **НЕ** добавляйте README, .gitignore или лицензию
5. Нажмите "Create repository"

### 2. Загрузите код на GitHub

После создания репозитория выполните в терминале (замените YOUR_USERNAME и YOUR_REPO_NAME на ваши данные):

```bash
git remote add origin https://github.com/YOUR_USERNAME/YOUR_REPO_NAME.git
git push -u origin main
```

### 3. Настройте GitHub Pages для публикации сайта

1. Перейдите в **Settings** вашего репозитория на GitHub
2. В левом меню найдите раздел **Pages**
3. В разделе **Source** выберите:
   - **Deploy from a branch**
   - **Branch**: `main`
   - **Folder**: `/ (root)`
4. Нажмите **Save**

### 4. Доступ к сайту

Через несколько минут ваш сайт будет доступен по адресу:
```
https://YOUR_USERNAME.github.io/YOUR_REPO_NAME/
```

Например, если ваш username `john` и репозиторий `big-in-japan-presentation`, адрес будет:
```
https://john.github.io/big-in-japan-presentation/
```

## Локальный запуск

Для локального просмотра презентации:

```bash
python3 -m http.server 8000
```

Затем откройте в браузере: http://localhost:8000

## Навигация

- Используйте стрелки влево/вправо для переключения слайдов
- Или кликайте на кнопки навигации в правом нижнем углу
- Или используйте клавиши со стрелками на клавиатуре

