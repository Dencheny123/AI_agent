# Модуль Skills

Модуль Skills предоставляет интеграцию с Browser Use API для получения и выполнения навыков.

## Базовое использование

```python
import asyncio
from browser_use.skills import SkillService

async def main():
    skill_ids = ['skill-id-1', 'skill-id-2']

    # Инициализировать сервис
    service = SkillService(skill_ids=skill_ids, api_key='ваш-api-ключ')

    # Получить все загруженные навыки (автоматически инициализирует при первом вызове)
    skills = await service.get_all_skills()

    # Выполнить навык (автоматически инициализирует при необходимости)
    result = await service.execute_skill(
        skill_id='skill-id-1',
        parameters={'param1': 'value1'}
    )

    if result.success:
        print(f'Успех! Результат: {result.result}')

    # Очистка
    await service.close()

asyncio.run(main())
```
