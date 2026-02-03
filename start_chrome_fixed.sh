#!/bin/bash

# Упрощенный скрипт для запуска Chrome с remote debugging в Git Bash на Windows

echo "========================================"
echo "🚀 ЗАПУСК CHROME С REMOTE DEBUGGING ДЛЯ GIT BASH"
echo "========================================"

DEBUG_PORT=9222
USER_DATA_DIR="$LOCALAPPDATA/Google/Chrome/User Data"

echo "Порт для дебагинга: $DEBUG_PORT"
echo "Профиль: $USER_DATA_DIR"
echo ""

# Проверяем, запущен ли уже Chrome
echo "🔍 Проверяю запущенные процессы Chrome..."
if tasklist | grep -q "chrome.exe"; then
    echo "⚠️  Chrome уже запущен. Закрываю все процессы Chrome..."
    taskkill /f /im chrome.exe > /dev/null 2>&1
    echo "   Все Chrome процессы закрыты"
    sleep 2
else
    echo "✅ Chrome не запущен, можно запускать"
fi

# Запускаем Chrome с remote debugging
echo ""
echo "🚀 Запускаю Chrome с remote debugging..."
echo "Команда: chrome --remote-debugging-port=$DEBUG_PORT --user-data-dir=\"$USER_DATA_DIR\""

# Простой запуск через start
start chrome --remote-debugging-port=$DEBUG_PORT --user-data-dir="$USER_DATA_DIR"

echo ""
echo "⏳ Жду 7 секунд для загрузки Chrome..."
sleep 7

# Проверяем, запустился ли Chrome
echo "🔍 Проверяю запуск Chrome..."
if tasklist | grep -q "chrome.exe"; then
    echo "✅ Chrome успешно запущен на порту $DEBUG_PORT"
else
    echo "❌ Chrome не запустился"
    echo "   Попробуйте запустить вручную в CMD:"
    echo "   chrome --remote-debugging-port=$DEBUG_PORT --user-data-dir=\"%LOCALAPPDATA%\\Google\\Chrome\\User Data\""
    exit 1
fi

echo ""
echo "📋 ИНСТРУКЦИЯ:"
echo "1. Дождитесь полной загрузки Chrome"
echo "2. Войдите в нужные сервисы (Telegram, почта и т.д.)"
echo "3. В другом окне терминала запустите AI агента:"
echo "   ./cdp_agent.sh"
echo ""
echo "🔗 Для проверки подключения:"
echo "   ./check_chrome_port.sh"
echo "   или откройте в браузере:"
echo "   http://localhost:$DEBUG_PORT/json/list"
echo ""
echo "🛑 Для остановки Chrome закройте окно браузера"
echo "   или используйте: taskkill /f /im chrome.exe"