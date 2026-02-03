# Browser-Use CLI

Быстрая, устойчивая автоматизация браузера из командной строки.

## Установка

```bash
# Из директории репозитория browser-use
uv pip install -e .
```

## Быстрый старт

```bash
# Открыть веб-страницу (автоматически запускает браузер)
browser-use open https://example.com

# Посмотреть кликабельные элементы с их индексами
browser-use state

# Кликнуть элемент по индексу
browser-use click 5

# Ввести текст в активный элемент
browser-use type "Привет, мир"

# Заполнить конкретное поле ввода (клик + ввод)
browser-use input 3 "john@example.com"

# Сделать скриншот
browser-use screenshot output.png

# Закрыть браузер
browser-use close
```

## Режимы браузера

```bash
# По умолчанию: headless Chromium
browser-use open https://example.com

# Видимое окно браузера
browser-use --headed open https://example.com

# Использовать ваш реальный Chrome (с существующими входами/куками)
browser-use --browser real open https://gmail.com

# Облачный браузер (требуется BROWSER_USE_API_KEY)
browser-use --browser remote open https://example.com
```

## Все команды

### Навигация

| Команда                   | Описание                  |
| ------------------------- | ------------------------- |
| `browser-use open <url>`  | Перейти по URL            |
| `browser-use back`        | Вернуться назад в истории |
| `browser-use scroll down` | Прокрутить вниз           |
| `browser-use scroll up`   | Прокрутить вверх          |

### Инспекция

| Команда                                  | Описание                                        |
| ---------------------------------------- | ----------------------------------------------- |
| `browser-use state`                      | Получить URL, заголовок и кликабельные элементы |
| `browser-use screenshot [путь]`          | Сделать скриншот (base64, если путь не указан)  |
| `browser-use screenshot --full путь.png` | Скриншот всей страницы                          |

### Взаимодействие

| Команда                                  | Описание                          |
| ---------------------------------------- | --------------------------------- |
| `browser-use click <индекс>`             | Кликнуть элемент по индексу       |
| `browser-use type "текст"`               | Ввести в активный элемент         |
| `browser-use input <индекс> "текст"`     | Кликнуть элемент, затем ввести    |
| `browser-use keys "Enter"`               | Отправить клавиши клавиатуры      |
| `browser-use keys "Control+a"`           | Отправить комбинацию клавиш       |
| `browser-use select <индекс> "значение"` | Выбрать опцию в выпадающем списке |

### Вкладки

| Команда                           | Описание                            |
| --------------------------------- | ----------------------------------- |
| `browser-use switch <вкладка>`    | Переключиться на вкладку по индексу |
| `browser-use close-tab`           | Закрыть текущую вкладку             |
| `browser-use close-tab <вкладка>` | Закрыть конкретную вкладку          |

### JavaScript и данные

| Команда                        | Описание                     |
| ------------------------------ | ---------------------------- |
| `browser-use eval "js код"`    | Выполнить JavaScript         |
| `browser-use extract "запрос"` | Извлечь данные с помощью LLM |

### Python (Устойчивая сессия)

```bash
browser-use python "x = 42"           # Установить переменную
browser-use python "print(x)"         # Доступ к переменной (выводит: 42)
browser-use python "print(browser.url)"  # Доступ к браузеру
browser-use python --vars             # Показать определенные переменные
browser-use python --reset            # Очистить пространство имен
browser-use python --file script.py   # Запустить Python файл
```

### Управление сессиями

| Команда                     | Описание                     |
| --------------------------- | ---------------------------- |
| `browser-use sessions`      | Список активных сессий       |
| `browser-use close`         | Закрыть сессию браузера      |
| `browser-use close --all`   | Закрыть все сессии           |
| `browser-use server status` | Проверить, запущен ли сервер |
| `browser-use server stop`   | Остановить сервер            |

## Глобальные опции

| Опция             | Описание                                                  |
| ----------------- | --------------------------------------------------------- |
| `--session ИМЯ`   | Использовать именованную сессию (по умолчанию: "default") |
| `--browser РЕЖИМ` | Режим браузера: chromium, real, remote                    |
| `--headed`        | Показать окно браузера                                    |
| `--profile ИМЯ`   | Профиль Chrome (режим real)                               |
| `--json`          | Вывод в формате JSON                                      |
| `--api-key КЛЮЧ`  | Переопределить API ключ                                   |

**Поведение сессии**: Все команды без `--session` используют одну и ту же сессию "default". Браузер остается открытым и повторно используется между командами. Используйте `--session ИМЯ` для параллельного запуска нескольких браузеров.

## Примеры

### Заполнить форму

```bash
browser-use open https://example.com/contact
browser-use state
# Показывает: [0] input "Name", [1] input "Email", [2] button "Submit"
browser-use input 0 "Иван Иванов"
browser-use input 1 "ivan@example.com"
browser-use click 2
```

### Извлечь данные с помощью JavaScript

```bash
browser-use open https://news.ycombinator.com
browser-use eval "Array.from(document.querySelectorAll('.titleline a')).slice(0,5).map(a => a.textContent)"
```

### Многосессионный рабочий процесс

```bash
browser-use --session work open https://work.example.com
browser-use --session personal open https://personal.example.com
browser-use --session work state
browser-use --session personal state
browser-use close --all
```

### Автоматизация на Python

```bash
browser-use open https://example.com
browser-use python "
for i in range(5):
    browser.scroll('down')
    browser.wait(0.5)
browser.screenshot('scrolled.png')
"
```

## Навык для Claude Code

Для [Claude Code](https://claude.ai/code) навык предоставляет более богатый контекст для автоматизации браузера:

```bash
mkdir -p ~/.claude/skills/browser-use
curl -o ~/.claude/skills/browser-use/SKILL.md \
  https://raw.githubusercontent.com/browser-use/browser-use/main/skills/browser-use/SKILL.md
```

## Как это работает

CLI использует архитектуру сервера сессий:

1. Первая команда запускает фоновый сервер (браузер остается открытым)
2. Последующие команды общаются через Unix socket
3. Браузер сохраняется между командами для быстрого взаимодействия
4. Сервер автоматически запускается при необходимости, останавливается с помощью `browser-use server stop`

Это дает вам задержку команд ~50мс вместо ожидания запуска браузера каждый раз.
