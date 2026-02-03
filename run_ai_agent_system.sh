#!/bin/bash

# Главный скрипт для запуска всей системы AI агента для Git Bash

echo "========================================"
echo "🤖 ПОЛНАЯ СИСТЕМА AI АГЕНТА ДЛЯ GIT BASH"
echo "========================================"
echo "Автоматизация браузера с полным ТЗ"
echo "========================================"

# Функция для отображения меню
show_menu() {
    echo ""
    echo "🎯 ВЫБЕРИТЕ РЕЖИМ РАБОТЫ:"
    echo "1. 🚀 Полный цикл (Chrome + AI агент) - РЕКОМЕНДУЕТСЯ"
    echo "2. 🔧 Только запуск Chrome с дебагингом"
    echo "3. 🤖 Только запуск AI агента (если Chrome уже запущен)"
    echo "4. 🔍 Проверить подключение к Chrome"
    echo "5. 📋 Показать инструкцию"
    echo "6. 🚪 Выход"
    echo ""
}

# Функция для полного цикла
full_cycle() {
    echo ""
    echo "🚀 ЗАПУСК ПОЛНОГО ЦИКЛА"
    echo "========================================"
    
    # Запускаем Chrome
    echo "1. Запускаю Chrome с remote debugging..."
    ./start_chrome_fixed.sh
    
    echo ""
    echo "2. После запуска Chrome:"
    echo "   - Дождитесь полной загрузки Chrome"
    echo "   - Войдите в нужные сервисы (Telegram, почта и т.д.)"
    echo "   - Затем запустите AI агента"
    
    echo ""
    read -p "Нажмите Enter когда будете готовы запустить AI агента..."
    
    echo ""
    echo "3. Проверяю подключение к Chrome..."
    ./check_chrome_port.sh
    
    echo ""
    echo "4. Запускаю AI агента..."
    echo "========================================"
    ./cdp_agent.sh
    
    echo ""
    echo "✅ Полный цикл завершен"
    echo "   Chrome продолжает работать"
    echo "   Для остановки Chrome: taskkill /f /im chrome.exe"
}

# Функция для показа инструкции
show_instructions() {
    echo ""
    echo "📋 ИНСТРУКЦИЯ ПО ИСПОЛЬЗОВАНИЮ:"
    echo "========================================"
    echo ""
    echo "1. ПОДГОТОВКА:"
    echo "   - Установите API ключ DeepSeek в browser-use/.env"
    echo "   - Установите зависимости: cd browser-use && pip install browser-use python-dotenv requests"
    echo ""
    echo "2. ЗАПУСК ПОЛНОГО ЦИКЛА (рекомендуется):"
    echo "   - Выберите вариант 1 в меню"
    echo "   - Дождитесь запуска Chrome"
    echo "   - Войдите в нужные сервисы (Telegram, почта)"
    echo "   - Запустите AI агента"
    echo ""
    echo "3. ПРИМЕРЫ ЗАДАЧ:"
    echo "   - 'Напиши сообщение в Telegram Web'"
    echo "   - 'Найди вакансии AI-инженера на hh.ru'"
    echo "   - 'Удали спам в Яндекс.Почте'"
    echo ""
    echo "4. УСТРАНЕНИЕ НЕПОЛАДОК:"
    echo "   - Если Chrome не запускается: ./start_chrome_fixed.sh"
    echo "   - Проверить подключение: ./check_chrome_port.sh"
    echo "   - Базовый агент: ./быстрый_агент.sh"
    echo ""
}

# Основной цикл
while true; do
    show_menu
    read -p "Выберите вариант (1-6): " choice
    
    case $choice in
        1)
            full_cycle
            ;;
        2)
            echo ""
            echo "🔧 ЗАПУСК CHROME С ДЕБАГИНГОМ"
            echo "========================================"
            ./start_chrome_fixed.sh
            ;;
        3)
            echo ""
            echo "🤖 ЗАПУСК AI АГЕНТА"
            echo "========================================"
            ./cdp_agent.sh
            ;;
        4)
            echo ""
            echo "🔍 ПРОВЕРКА ПОДКЛЮЧЕНИЯ К CHROME"
            echo "========================================"
            ./check_chrome_port.sh
            ;;
        5)
            show_instructions
            ;;
        6)
            echo ""
            echo "👋 Выход из системы..."
            echo "========================================"
            exit 0
            ;;
        *)
            echo "❌ Неверный выбор. Попробуйте снова."
            ;;
    esac
    
    echo ""
    read -p "Нажмите Enter чтобы вернуться в меню..."
done