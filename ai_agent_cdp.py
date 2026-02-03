#!/usr/bin/env python3
"""
AI агент для автоматизации браузера с поддержкой CDP (Chrome DevTools Protocol)
Подключается к уже запущенному Chrome через remote debugging порт
"""

import asyncio
import os
import sys
from dotenv import load_dotenv

# Загружаем переменные окружения
load_dotenv('browser-use/.env')

async def run_cdp_agent(task: str, debug_port: int = 9222):
    """Запускает AI агента с подключением к Chrome через CDP"""
    try:
        from browser_use import Agent, Browser
        from browser_use.llm import ChatDeepSeek
        
        api_key = os.getenv('DEEPSEEK_API_KEY')
        if not api_key:
            print("❌ Ошибка: API ключ DeepSeek не найден")
            print("   Установите DEEPSEEK_API_KEY в файле browser-use/.env")
            return False
        
        print("=" * 60)
        print("🤖 AI AGENT С ПОДКЛЮЧЕНИЕМ ЧЕРЕЗ CDP")
        print("=" * 60)
        print(f"Задача: {task}")
        print(f"Порт CDP: {debug_port}")
        print("-" * 60)
        
        # Настройка браузера для подключения через CDP
        # В browser-use для подключения к существующему Chrome используется cdp_url
        browser_config = {
            'headless': False,
            'cdp_url': f'http://localhost:{debug_port}'
        }
        
        # Создаем браузер
        print("🔗 Подключаюсь к Chrome через CDP...")
        try:
            browser = Browser(**browser_config)
        except Exception as e:
            print(f"❌ Ошибка подключения к Chrome: {e}")
            print("   Убедитесь, что Chrome запущен с параметром:")
            print(f"   --remote-debugging-port={debug_port}")
            print("   Или используйте базовый агент: ./быстрый_агент.sh")
            return False
        
        # Создаем модель DeepSeek
        llm = ChatDeepSeek(
            model='deepseek-chat',
            api_key=api_key,
        )
        
        # Системный промпт для агента с полным ТЗ
        system_prompt = """Ты - автономный AI агент для автоматизации браузера.

ТРЕБОВАНИЯ К РЕШЕНИЮ:
1. Должен открываться браузер и должна быть возможность написать агенту задачу
2. Агент должен работать полностью автономно
3. Нельзя использовать заготовки действий агента
4. Нельзя использовать преднаписанные селекторы
5. Агент должен сам определять, что делать дальше

ПРИМЕРЫ ЗАДАЧ:
1. Удаление спама в почте: прочитать последние 10 писем и удалить спам
2. Заказ еды: найти BBQ-бургер и картошку фри, добавить в корзину
3. Поиск вакансий: найти 3 подходящие вакансии AI-инженера и откликнуться

ИНСТРУКЦИИ ДЛЯ АГЕНТА:
1. Исследуй страницу и находи нужные элементы самостоятельно
2. Кликай, вводи текст, скролли по необходимости
3. Переходи между страницами если нужно
4. Если встречаешь ошибку - попробуй другой подход
5. Для деструктивных действий (удаление, оплата) спроси подтверждение
6. Сообщи результат выполнения

Формат вывода: стандартный browser-use
"""
        
        # Создаем агента
        agent = Agent(
            task=task,
            llm=llm,
            browser=browser,
            use_vision=False,
            max_steps=30,
            override_system_message=system_prompt
        )
        
        print("🚀 Запускаю агента...")
        print("-" * 60)
        
        # Запускаем выполнение
        result = await agent.run()
        
        print("-" * 60)
        print("✅ ЗАДАЧА ВЫПОЛНЕНА!")
        print("-" * 60)
        
        return True
        
    except Exception as e:
        print(f"❌ Ошибка: {type(e).__name__}: {e}")
        import traceback
        traceback.print_exc()
        return False

async def interactive_mode():
    """Интерактивный режим работы с CDP"""
    print("=" * 60)
    print("🎮 ИНТЕРАКТИВНЫЙ РЕЖИМ AI AGENT (CDP)")
    print("=" * 60)
    
    # Проверяем подключение к Chrome
    debug_port = 9222
    print(f"Проверяю подключение к Chrome на порту {debug_port}...")
    
    import requests
    try:
        response = requests.get(f'http://localhost:{debug_port}/json/list', timeout=2)
        if response.status_code == 200:
            print("✅ Chrome запущен и доступен через CDP")
        else:
            print("⚠️  Chrome не отвечает на порту 9222")
            print("   Запустите Chrome с remote debugging:")
            print("   ./start_chrome_with_debugging.sh")
            return
    except:
        print("❌ Не удалось подключиться к Chrome")
        print("   Убедитесь, что Chrome запущен с параметром:")
        print("   --remote-debugging-port=9222")
        print("   Запустите Chrome: ./start_chrome_fixed.sh")
        return
    
    while True:
        print("\n" + "=" * 60)
        print("Введите задачу для агента (или 'выход' для завершения):")
        task = input("> ").strip()
        
        if task.lower() in ['выход', 'exit', 'quit']:
            print("👋 Завершение работы...")
            break
        
        if not task:
            print("⚠️  Задача не может быть пустой")
            continue
        
        print(f"\nВыполняю задачу: {task}")
        print("=" * 60)
        
        success = await run_cdp_agent(task)
        
        if success:
            print("✅ Задача выполнена успешно!")
        else:
            print("❌ При выполнении задачи возникли ошибки")

def main():
    """Основная функция"""
    if len(sys.argv) > 1:
        # Режим командной строки
        task = ' '.join(sys.argv[1:])
        
        print(f"Задача из командной строки: {task}")
        asyncio.run(run_cdp_agent(task))
    else:
        # Интерактивный режим
        asyncio.run(interactive_mode())

if __name__ == '__main__':
    main()