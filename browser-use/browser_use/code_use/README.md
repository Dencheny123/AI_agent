# Режим Code-Use

Code-Use Mode - это система выполнения кода, подобная Notebook, для автоматизации браузера. Вместо того чтобы агент выбирал из предопределенного набора действий, LLM пишет код Python, который выполняется в устойчивом пространстве имен со всеми доступными функциями управления браузером.

## Решаемая проблема

**Code-Use Mode решает это**, предоставляя агенту среду выполнения Python, где он может:

- Сохранять извлеченные данные в переменных
- Перебирать страницы программно
- Комбинировать результаты из нескольких извлечений
- Обрабатывать и фильтровать данные перед сохранением
- Использовать условную логику для решения, что делать дальше
- Выводить больше токенов, чем пишет LLM

### Пространство имен

Пространство имен инициализируется с:

**Функции управления браузером:**

- `navigate(url)` - Перейти по URL
- `click(index)` - Кликнуть элемент
- `input(index, text)` - Ввести текст
- `scroll(down, pages)` - Прокрутить страницу
- `upload_file(path)` - Загрузить файл
- `evaluate(code, variables={})` - Выполнить JavaScript
- `done(text, success, files_to_display=[])` - Отметить задачу завершенной

**Пользовательская функция evaluate():**

```python
# Возвращает значения напрямую, не обернутые в ActionResult
result = await evaluate('''
(function(){
  return Array.from(document.querySelectorAll('.product')).map(p => ({
    name: p.querySelector('.name').textContent,
    price: p.querySelector('.price').textContent
  }))
})()
''')
# result теперь список словарей, готовый к использованию!
```

**Утилиты:**
Агент может просто использовать пакеты, такие как `requests`, `pandas`, `numpy`, `matplotlib`, `BeautifulSoup`, `tabulate`, `csv`, ...

Агент будет писать код, например:

### Шаг 1: Навигация

```python
# Перейти на первую страницу
await navigate(url='https://example.com/products?page=1')
```

### Шаг 2: Проанализировать наше состояние DOM и написать код для извлечения нужных данных.

```js extract_products
(function () {
  return Array.from(document.querySelectorAll('.product')).map((p) => ({
    name: p.querySelector('.name')?.textContent || '',
    price: p.querySelector('.price')?.textContent || '',
    rating: p.querySelector('.rating')?.textContent || '',
  }));
})();
```

```python
# Извлечь продукты с помощью JavaScript
all_products = []
for page in range(1, 6):
    if page > 1:
        await navigate(url=f'https://example.com/products?page={page}')

    products = await evaluate(extract_products)
    all_products.extend(products)
    print(f'Страница {page}: Найдено {len(products)} продуктов')
```

### Шаг 3: Проанализировать вывод и сохранить данные в файл

```python
# Сохранить в файл
import json
with open('products.json', 'w') as f:
    json.dump(all_products, f, indent=2)

print(f'Всего: {len(all_products)} продуктов сохранено в products.json')
await done(text='Все продукты извлечены', success=True, files_to_display=['products.json'])
```
