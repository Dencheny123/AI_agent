#!/bin/bash

# Скрипт для запуска AI агента с подключением к Chrome через CDP
# Требует предварительного запуска Chrome с remote debugging

echo "========================================"
echo "🤖 AI AGENT С ПОДКЛЮЧЕНИЕМ ЧЕРЕЗ CDP"
echo "========================================"
echo "Скрипт запуска для Git Bash"
echo "========================================"

# Проверяем подключение к Chrome
DEBUG_PORT=9222
CHECK_URL="http://localhost:$DEBUG_PORT/json/list"

echo "Проверяю подключение к Chrome на порту $DEBUG_PORT..."
echo ""

if command -v curl &> /dev/null; then
    RESPONSE=$(curl -s $CHECK_URL 2>/dev/null)
    if [ $? -ne 0 ] || [ -z "$RESPONSE" ]; then
        echo "❌ Chrome не запущен или недоступен на порту $DEBUG_PORT"
        echo ""
        echo "📋 РЕШЕНИЕ:"
        echo "1. Запустите Chrome с remote debugging:"
        echo "   ./start_chrome_fixed.sh"
        echo "2. Или запустите вручную в CMD:"
        echo "   chrome --remote-debugging-port=$DEBUG_PORT --user-data-dir=\"%LOCALAPPDATA%\\Google\\Chrome\\User Data\""
        echo "3. Дождитесь полной загрузки Chrome"
        echo "4. Войдите в нужные сервисы (Telegram, почта и т.д.)"
        echo ""
        echo "После запуска Chrome запустите этот скрипт снова"
        exit 1
    fi
else
    echo "⚠️  curl не установлен, проверка подключения пропущена"
    echo "   Убедитесь, что Chrome запущен на порту $DEBUG_PORT"
    read -p "Продолжить? (y/n): " -n 1 -r
    echo
    if [[ ! $REPLY =~ ^[Yy]$ ]]; then
        exit 1
    fi
fi

echo "✅ Chrome доступен на порту $DEBUG_PORT"
echo ""

# Переходим в папку проекта
cd "$(dirname "$0")"

# Проверяем наличие виртуального окружения
if [ ! -d "browser-use/.venv" ]; then
    echo "❌ Виртуальное окружение не найдено"
    echo "   Создайте виртуальное окружение:"
    echo "   cd browser-use"
    echo "   python -m venv .venv"
    echo "   source .venv/Scripts/activate"
    echo "   pip install browser-use python-dotenv requests"
    exit 1
fi

# Активируем виртуальное окружение
source browser-use/.venv/Scripts/activate

# Проверяем наличие файла .env
if [ ! -f "browser-use/.env" ]; then
    echo "⚠️  Файл .env не найден"
    echo "   Создайте файл browser-use/.env на основе browser-use/.env.example"
    echo "   Установите API ключ DeepSeek: DEEPSEEK_API_KEY=ваш_ключ"
    exit 1
fi

# Проверяем наличие API ключа
if ! grep -q "DEEPSEEK_API_KEY=" browser-use/.env; then
    echo "❌ API ключ DeepSeek не найден в browser-use/.env"
    echo "   Добавьте строку: DEEPSEEK_API_KEY=ваш_ключ"
    exit 1
fi

echo "✅ Все проверки пройдены"
echo "========================================"
echo ""
echo "🎯 ВАРИАНТЫ ЗАПУСКА:"
echo "1. Интерактивный режим (рекомендуется)"
echo "2. Задача из командной строки"
echo ""
read -p "Выберите вариант (1/2): " -n 1 -r
echo
echo ""

case $REPLY in
    1)
        echo "🚀 Запускаю интерактивный режим..."
        echo "========================================"
        python ./ai_agent_cdp.py
        ;;
    2)
        echo "Введите задачу для AI агента:"
        read -r task
        if [ -z "$task" ]; then
            echo "❌ Задача не может быть пустой"
            exit 1
        fi
        echo ""
        echo "🚀 Запускаю агента с задачей: $task"
        echo "========================================"
        python ./ai_agent_cdp.py "$task"
        ;;
    *)
        echo "❌ Неверный выбор"
        exit 1
        ;;
esac

echo ""
echo "========================================"
echo "Работа агента завершена"
echo "Нажмите любую клавишу для выхода..."
read -n 1 -s