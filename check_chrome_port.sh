#!/bin/bash

# Скрипт для проверки подключения к Chrome через remote debugging в Git Bash

DEBUG_PORT=${1:-9222}
CHECK_URL="http://localhost:$DEBUG_PORT/json/list"

echo "========================================"
echo "🔍 ПРОВЕРКА ПОДКЛЮЧЕНИЯ К CHROME ДЛЯ GIT BASH"
echo "========================================"
echo "Порт: $DEBUG_PORT"
echo "URL: $CHECK_URL"
echo ""

# Проверяем, запущен ли Chrome
echo "🔍 Проверяю запущенные процессы Chrome..."
if tasklist | grep -q "chrome.exe"; then
    echo "✅ Chrome запущен"
else
    echo "❌ Chrome не запущен"
    echo ""
    echo "📋 РЕШЕНИЕ:"
    echo "1. Запустите Chrome с remote debugging:"
    echo "   ./start_chrome_fixed.sh"
    echo "2. Или запустите вручную в CMD:"
    echo "   chrome --remote-debugging-port=$DEBUG_PORT --user-data-dir=\"%LOCALAPPDATA%\\Google\\Chrome\\User Data\""
    exit 1
fi

# Пробуем получить данные от Chrome
echo ""
echo "🔗 Пробую подключиться к Chrome на порту $DEBUG_PORT..."
if command -v curl &> /dev/null; then
    RESPONSE=$(curl -s $CHECK_URL 2>/dev/null)
    if [ $? -eq 0 ] && [ -n "$RESPONSE" ]; then
        echo "✅ Успешное подключение к Chrome!"
        echo ""
        echo "📊 ИНФОРМАЦИЯ О СЕССИИ:"
        echo "$RESPONSE" | python -m json.tool 2>/dev/null || echo "$RESPONSE"
    else
        echo "⚠️  Не удалось получить данные от Chrome"
        echo "   Возможно Chrome запущен без remote debugging"
        echo "   Запустите: ./start_chrome_fixed.sh"
    fi
elif command -v wget &> /dev/null; then
    RESPONSE=$(wget -qO- $CHECK_URL 2>/dev/null)
    if [ $? -eq 0 ] && [ -n "$RESPONSE" ]; then
        echo "✅ Успешное подключение к Chrome!"
        echo ""
        echo "📊 ИНФОРМАЦИЯ О СЕССИИ:"
        echo "$RESPONSE" | python -m json.tool 2>/dev/null || echo "$RESPONSE"
    else
        echo "⚠️  Не удалось получить данные от Chrome"
    fi
else
    echo "ℹ️  Установите curl или wget для детальной проверки"
    echo "   Для быстрой проверки откройте в браузере:"
    echo "   http://localhost:$DEBUG_PORT/json/list"
fi

echo ""
echo "========================================"
echo "📋 СЛЕДУЮЩИЕ ШАГИ:"
echo "1. Если подключение успешно - запускайте AI агента: ./cdp_agent.sh"
echo "2. Если нет - перезапустите Chrome: ./start_chrome_fixed.sh"
echo "3. Убедитесь, что Chrome запущен с параметром: --remote-debugging-port=$DEBUG_PORT"
echo "========================================"