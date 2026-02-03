#!/bin/bash

# Скрипт для запуска AI агента в Git Bash

echo "========================================"
echo "🤖 AI AGENT ДЛЯ АВТОМАТИЗАЦИИ БРАУЗЕРА"
echo "========================================"
echo "Скрипт запуска для Git Bash"
echo "========================================"

# Переходим в папку browser-use
cd browser-use

# Проверяем наличие виртуального окружения
if [ ! -d ".venv" ]; then
    echo "❌ Виртуальное окружение не найдено"
    echo "   Создайте виртуальное окружение:"
    echo "   python -m venv .venv"
    echo "   source .venv/bin/activate"
    echo "   pip install browser-use python-dotenv"
    exit 1
fi

# Активируем виртуальное окружение
source .venv/Scripts/activate

# Проверяем наличие файла .env
if [ ! -f ".env" ]; then
    echo "⚠️  Файл .env не найден"
    echo "   Создайте файл .env на основе .env.example"
    echo "   Установите API ключ DeepSeek: DEEPSEEK_API_KEY=ваш_ключ"
    exit 1
fi

# Проверяем наличие API ключа
if ! grep -q "DEEPSEEK_API_KEY=" .env; then
    echo "❌ API ключ DeepSeek не найден в .env"
    echo "   Добавьте строку: DEEPSEEK_API_KEY=ваш_ключ"
    exit 1
fi

echo "✅ Все проверки пройдены"
echo "========================================"
echo "Запускаю AI агента..."
echo "========================================"

# Запускаем основной скрипт
python ./ai_agent_main.py

# Держим терминал открытым после завершения
echo ""
echo "========================================"
echo "Работа агента завершена"
echo "Нажмите любую клавишу для выхода..."
read -n 1 -s