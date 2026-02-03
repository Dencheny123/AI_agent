# Browser Actor

Browser Actor — это библиотека веб-автоматизации, построенная на CDP (Chrome DevTools Protocol), которая предоставляет возможности низкоуровневой автоматизации браузера в экосистеме browser-use.

## Использование

### Интегрировано с Browser (Рекомендуется)

```python
from browser_use import Browser  # Псевдоним для BrowserSession

# Создать и запустить сессию браузера
browser = Browser()
await browser.start()

# Создать новые вкладки и навигировать
page = await browser.new_page("https://example.com")
pages = await browser.get_pages()
current_page = await browser.get_current_page()
```

### Прямой доступ к Page (Продвинутый)

```python
from browser_use.actor import Page, Element, Mouse

# Создать страницу с существующей сессией браузера
page = Page(browser_session, target_id, session_id)
```

## Базовые операции

```python
# Управление вкладками
page = await browser.new_page()  # Создать пустую вкладку
page = await browser.new_page("https://example.com")  # Создать вкладку с URL
pages = await browser.get_pages()  # Получить все существующие вкладки
await browser.close_page(page)  # Закрыть конкретную вкладку

# Навигация
await page.goto("https://example.com")
await page.go_back()
await page.go_forward()
await page.reload()
```

## Операции с элементами

```python
# Найти элементы по CSS селектору
elements = await page.get_elements_by_css_selector("input[type='text']")
buttons = await page.get_elements_by_css_selector("button.submit")

# Получить элемент по backend node ID
element = await page.get_element(backend_node_id=12345)

# Поиск элементов с помощью AI (требуется LLM)
element = await page.get_element_by_prompt("кнопка поиска", llm=your_llm)
element = await page.must_get_element_by_prompt("форма входа", llm=your_llm)
```

> **Примечание**: `get_elements_by_css_selector` возвращает результат немедленно без ожидания видимости.

## Взаимодействие с элементами

```python
# Действия с элементами
await element.click(button='left', click_count=1, modifiers=['Control'])
await element.fill("Привет, мир")  # Сначала очищает, затем вводит
await element.hover()
await element.focus()
await element.check()  # Переключить checkbox/radio
await element.select_option(["option1", "option2"])  # Для выпадающего списка/select
await element.drag_to(target_element)  # Перетаскивание

# Свойства элементов
value = await element.get_attribute("value")
box = await element.get_bounding_box()  # Возвращает BoundingBox или None
info = await element.get_basic_info()  # Комплексная информация об элементе
screenshot_b64 = await element.screenshot(format='png')

# Выполнить JavaScript на элементе (this контекст — это элемент)
text = await element.evaluate("() => this.textContent")
await element.evaluate("(color) => this.style.backgroundColor = color", "yellow")
classes = await element.evaluate("() => Array.from(this.classList)")
```

## Операции с мышью

```python
# Операции с мышью
mouse = await page.mouse
await mouse.click(x=100, y=200, button='left', click_count=1)
await mouse.move(x=300, y=400, steps=1)
await mouse.down(button='left')  # Нажать кнопку
await mouse.up(button='left')    # Отпустить кнопку
await mouse.scroll(x=0, y=100, delta_x=0, delta_y=-500)  # Прокрутка по координатам
```

## Операции со страницей

```python
# Выполнение JavaScript
result = await page.evaluate('() => document.title')  # Должен использовать формат стрелочной функции
result = await page.evaluate('(x, y) => x + y', 10, 20)  # С аргументами

# Ввод с клавиатуры
await page.press("Control+A")  # Поддерживаются комбинации клавиш
await page.press("Escape")     # Одиночные клавиши

# Управление страницей
await page.set_viewport_size(width=1920, height=1080)
page_screenshot = await page.screenshot()  # PNG по умолчанию
page_png = await page.screenshot(format="png", quality=90)

# Информация о странице
url = await page.get_url()
title = await page.get_title()
```

## Функции с использованием AI

```python
# Извлечение содержимого с использованием LLM
from pydantic import BaseModel

class ProductInfo(BaseModel):
    name: str
    price: float
    description: str

# Извлечь структурированные данные с текущей страницы
products = await page.extract_content(
    "Найти все продукты с их названиями, ценами и описаниями",
    ProductInfo,
    llm=your_llm
)
```

## Основные классы

- **BrowserSession** (псевдоним **Browser**): Основной менеджер сессий браузера с операциями над вкладками
- **Page**: Представляет отдельную вкладку браузера или iframe для операций на уровне страницы
- **Element**: Отдельный DOM элемент для взаимодействий и доступа к свойствам
- **Mouse**: Операции с мышью на странице (клик, перемещение, прокрутка)

## Справочник API

### Методы BrowserSession (Управление вкладками)

- `start()` — Инициализировать и запустить сессию браузера
- `stop()` — Остановить сессию браузера (браузер остается живым)
- `kill()` — Завершить процесс браузера и сбросить все состояние
- `new_page(url=None)` → `Page` — Создать пустую вкладку или перейти по URL
- `get_pages()` → `list[Page]` — Получить все доступные страницы
- `get_current_page()` → `Page | None` — Получить текущую сфокусированную страницу
- `close_page(page: Page | str)` — Закрыть страницу по объекту или ID
- Управление сессиями и операции с CDP клиентом

### Методы Page (Операции со страницей)

- `get_elements_by_css_selector(selector: str)` → `list[Element]` — Найти элементы по CSS селектору
- `get_element(backend_node_id: int)` → `Element` — Получить элемент по backend node ID
- `get_element_by_prompt(prompt: str, llm)` → `Element | None` — Поиск элементов с помощью AI
- `must_get_element_by_prompt(prompt: str, llm)` → `Element` — Поиск элементов с помощью AI (вызывает исключение, если не найден)
- `extract_content(prompt: str, structured_output: type[T], llm)` → `T` — Извлечь структурированные данные с использованием LLM
- `goto(url: str)` — Перейти на URL на этой странице
- `go_back()`, `go_forward()` — Навигация по истории (с обработкой ошибок)
- `reload()` — Перезагрузить текущую страницу
- `evaluate(page_function: str, *args)` → `str` — Выполнить JavaScript (ОБЯЗАТЕЛЬНО использовать формат (...args) =>)
- `press(key: str)` — Нажать клавишу на странице (поддерживает формат "Control+A")
- `set_viewport_size(width: int, height: int)` — Установить размеры области просмотра
- `screenshot(format='png', quality=None)` → `str` — Сделать скриншот страницы, вернуть base64
- `get_url()` → `str`, `get_title()` → `str` — Получить информацию о странице
- `mouse` → `Mouse` — Получить интерфейс мыши для этой страницы

### Методы Element (DOM взаимодействия)

- `click(button='left', click_count=1, modifiers=None)` — Кликнуть элемент с расширенными запасными вариантами
- `fill(text: str, clear=True)` — Заполнить поле ввода текстом (сначала очищает по умолчанию)
- `hover()` — Навести курсор на элемент
- `focus()` — Сфокусировать элемент
- `check()` — Переключить checkbox/radio кнопку (кликает для изменения состояния)
- `select_option(values: str | list[str])` — Выбрать опции выпадающего списка
- `drag_to(target_element: Element | Position, source_position=None, target_position=None)` — Перетащить к целевому элементу
- `evaluate(page_function: str, *args)` → `str` — Выполнить JavaScript на элементе (this = элемент)
- `get_attribute(name: str)` → `str | None` — Получить значение атрибута
- `get_bounding_box()` → `BoundingBox | None` — Получить позицию/размер элемента
- `screenshot(format='png', quality=None)` → `str` — Сделать скриншот элемента, вернуть base64
- `get_basic_info()` → `ElementInfo` — Получить комплексную информацию об элементе

### Методы Mouse (Координатные операции)

- `click(x: int, y: int, button='left', click_count=1)` — Кликнуть по координатам
- `move(x: int, y: int, steps=1)` — Переместиться к координатам
- `down(button='left', click_count=1)`, `up(button='left', click_count=1)` — Нажать/отпустить кнопку
- `scroll(x=0, y=0, delta_x=None, delta_y=None)` — Прокрутить страницу по координатам

## Определения типов

### Position

```python
class Position(TypedDict):
    x: float
    y: float
```

### BoundingBox

```python
class BoundingBox(TypedDict):
    x: float
    y: float
    width: float
    height: float
```

### ElementInfo

```python
class ElementInfo(TypedDict):
    backendNodeId: int          # CDP backend node ID
    nodeId: int | None          # CDP node ID
    nodeName: str               # HTML имя тега (например, "DIV", "INPUT")
    nodeType: int               # Тип DOM узла
    nodeValue: str | None       # Текстовое содержимое для текстовых узлов
    attributes: dict[str, str]  # HTML атрибуты
    boundingBox: BoundingBox | None  # Позиция и размер элемента
    error: str | None           # Сообщение об ошибке, если получение информации не удалось
```

## Важные примечания по использованию

**Это browser-use actor, НЕ Playwright или Selenium.** Используйте только методы, задокументированные выше.

### Критические правила JavaScript

- `page.evaluate()` и `element.evaluate()` ОБЯЗАТЕЛЬНО должны использовать формат стрелочной функции `(...args) => {}`
- Всегда возвращает строку (объекты автоматически преобразуются в JSON)
- Используйте одинарные кавычки вокруг функции: `page.evaluate('() => document.title')`
- Для сложных селекторов в JS: `'() => document.querySelector("input[name=\\"email\\"]")'`
- `element.evaluate()`: контекст `this` автоматически привязан к элементу

### Ограничения методов

- `get_elements_by_css_selector()` возвращает результат немедленно (без автоматического ожидания)
- Для выпадающих списков: используйте `element.select_option()`, НЕ `element.fill()`
- Отправка формы: нажмите кнопку отправки или используйте `page.press("Enter")`
- Нет таких методов как: `element.submit()`, `element.dispatch_event()`, `element.get_property()`

### Предотвращение ошибок

- Всегда проверяйте изменения состояния страницы с помощью `page.get_url()`, `page.get_title()`
- Используйте `element.get_attribute()` для проверки свойств элемента
- Проверяйте CSS селекторы перед использованием
- Управляйте временем навигации с помощью соответствующих вызовов `asyncio.sleep()`

### Функции AI

- `get_element_by_prompt()` и `extract_content()` требуют экземпляр LLM
- Эти методы используют анализ DOM и парсинг структурированного вывода
- Лучше всего подходят для сложных задач понимания страниц и извлечения данных
