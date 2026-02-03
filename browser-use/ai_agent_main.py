"""
Главный файл для запуска AI агента для автоматизации браузера
"""

import asyncio
import os
import sys
from dotenv import load_dotenv

# Загружаем переменные окружения
load_dotenv('browser-use/.env')

async def run_agent(task: str, use_real_profile: bool = True):
    """Запускает AI агента для выполнения задачи"""
    try:
        from browser_use import Agent, Browser
        from browser_use.llm import ChatDeepSeek
        
        api_key = os.getenv('DEEPSEEK_API_KEY')
        if not api_key:
            print("❌ Ошибка: API ключ DeepSeek не найден")
            print("   Установите DEEPSEEK_API_KEY в файле browser-use/.env")
            return False
        
        print("=" * 60)
        print("🤖 AI AGENT ДЛЯ АВТОМАТИЗАЦИИ БРАУЗЕРА")
        print("=" * 60)
        print(f"Задача: {task}")
        print("-" * 60)
        
        # Настройка браузера
        browser_config = {'headless': False}
        
        if use_real_profile:
            user_data_dir = os.getenv('BROWSER_USE_USER_DATA_DIR')
            if user_data_dir and os.path.exists(user_data_dir):
                browser_config['user_data_dir'] = user_data_dir
                browser_config['profile_directory'] = 'Default'
                print("✅ Используется реальный профиль Chrome")
            else:
                print("⚠️  Реальный профиль не найден, используется стандартный браузер")
        
        # Создаем браузер
        browser = Browser(**browser_config)
        
        # Создаем модель DeepSeek
        llm = ChatDeepSeek(
            model='deepseek-chat',
            api_key=api_key,
        )
        
        # Системный промпт для агента
        system_prompt = """Ты - AI агент для автоматизации браузера.
        
        Твоя задача: выполнить задачу пользователя, используя браузер.
        
        Инструкции:
        1. Анализируй страницу и находи нужные элементы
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
            max_steps=20,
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
    """Интерактивный режим работы"""
    print("=" * 60)
    print("🎮 ИНТЕРАКТИВНЫЙ РЕЖИМ AI AGENT")
    print("=" * 60)
    
    while True:
        print("\nВведите задачу для агента (или 'выход' для завершения):")
        task = input("> ").strip()
        
        if task.lower() in ['выход', 'exit', 'quit']:
            print("👋 Завершение работы...")
            break
        
        if not task:
            print("⚠️  Задача не может быть пустой")
            continue
        
        print("\nИспользовать реальный профиль Chrome? (y/n):")
        use_real = input("> ").strip().lower() == 'y'
        
        print(f"\nВыполняю задачу: {task}")
        print("=" * 60)
        
        success = await run_agent(task, use_real)
        
        if success:
            print("✅ Задача выполнена успешно!")
        else:
            print("❌ При выполнении задачи возникли ошибки")

def main():
    """Основная функция"""
    if len(sys.argv) > 1:
        # Режим командной строки
        task = ' '.join(sys.argv[1:])
        use_real_profile = True
        
        print(f"Задача из командной строки: {task}")
        asyncio.run(run_agent(task, use_real_profile))
    else:
        # Интерактивный режим
        asyncio.run(interactive_mode())

if __name__ == '__main__':
    main()