# Allekeys

**Горячие клавиши по режимам и переключение слоёв в Cadence Allegro PCB Editor**

Выбирайте режим клавишами F1–F4 или через меню Allegro. Allekeys подхватит нужный профиль прямо в текущем сеансе. На многослойной плате переключайте активный слой колесом мыши.

[Установка](#установка) · [Сочетания](#сочетания) · [Настройка](#настройка)

## Установка

1. Откройте папку `pcbenv`, которую использует Allegro, и клонируйте туда репозиторий.

   ```powershell
   git clone https://github.com/Quarterblad/Allekeys.git Allekeys
   ```

   Если скачали ZIP, распакуйте его так, чтобы `hotkeys.ini` лежал в `pcbenv/Allekeys`.

2. Добавьте в `pcbenv/allegro.ilinit` две строки. Если файла ещё нет, создайте его.

   ```lisp
   load(strcat(axlGetVariable("localenv") "/Allekeys/ModeHotkeys.il"))
   load(strcat(axlGetVariable("localenv") "/Allekeys/layersScroll.il"))
   ```

3. Если хотите подключить настройки среды из комплекта, просмотрите [`user_settings.ini`](user_settings.ini) и укажите путь к своему `pcbenv` в строке `set scriptpath`. Затем добавьте в `pcbenv/env` после `source $TELENV`:

   ```text
   source $localenv/Allekeys/user_settings.ini
   ```

4. Перезапустите Allegro. Попробуйте <kbd>F2</kbd> для размещения и <kbd>F3</kbd> для трассировки. На открытой плате проверьте переключение слоёв через <kbd>Ctrl</kbd> + колесо.

> [!TIP]
> При обновлении со старой версии уберите из своего `env` подключения прежних профилей и скопированные назначения Allekeys. Проверьте, нет ли там дубликатов параметров из `user_settings.ini`.

## Сочетания

| Клавиша | Режим | Что доступно |
| --- | --- | --- |
| <kbd>F1</kbd> | General Edit | Общие сочетания |
| <kbd>F2</kbd> | Placement Edit | Размещение, перенос и поворот компонентов |
| <kbd>F3</kbd> | Etch Edit | Трассировка, подгонка задержки и смена ширины |
| <kbd>F4</kbd> | Shape Edit | Создание и редактирование медных полигонов |

Профиль режима дополняет общие сочетания и может переопределять их. Например, <kbd>N</kbd> по умолчанию вызывает **Next**, в Etch Edit — **Neck**, а в Shape Edit — назначение сети полигону. При возврате в General Edit восстанавливается **Next**.

### Переключение слоёв

| Сочетание | Действие |
| --- | --- |
| <kbd>Ctrl</kbd> + колесо вверх | Предыдущий проводящий слой |
| <kbd>Ctrl</kbd> + колесо вниз | Следующий проводящий слой |
| <kbd>Shift</kbd> + колесо вверх | Верхний слой |
| <kbd>Shift</kbd> + колесо вниз | Нижний слой |

Скрипт меняет активный слой трассировки и обновляет видимость под этот слой.

### Справочник по клавишам

<details>
<summary>Общие сочетания</summary>

| Клавиша | Действие |
| --- | --- |
| <kbd>N</kbd> / <kbd>D</kbd> | Next / Done |
| <kbd>Z</kbd> / <kbd>Esc</kbd> | Oops / Cancel |
| <kbd>Ctrl</kbd> + <kbd>C</kbd> | Copy |
| <kbd>Del</kbd> | Delete со всеми категориями Find Filter |
| <kbd>G</kbd> | Перебор шага сетки 0.01, 0.025, 0.05 |
| <kbd>Shift</kbd> + <kbd>G</kbd> | Перебор шага сетки 0.1, 0.25, 0.5, 1 |
| <kbd>Ctrl</kbd> + <kbd>G</kbd> | Переключение видимости сетки и установка шага 0.05 |
| <kbd>I</kbd> | Сведения об объекте |
| <kbd>R</kbd> | Угол 90° для активной операции |
| <kbd>Home</kbd> | Zoom Fit |
| <kbd>Shift</kbd> + <kbd>O</kbd> | Прозрачность площадок и полигонов |
| <kbd>Shift</kbd> + <kbd>F</kbd> | Штриховка фиксированных объектов |

</details>

<details>
<summary>Placement Edit · F2</summary>

| Клавиша | Действие |
| --- | --- |
| <kbd>F</kbd> | Перенос компонента на другую сторону платы |
| <kbd>I</kbd> | Выбор объекта (Pick) |
| <kbd>P</kbd> | Ручное размещение компонентов |
| <kbd>S</kbd> | Spin с шагом 45° |
| <kbd>M</kbd> | Move с инкрементальным поворотом |
| <kbd>O</kbd> | Привязка к началу координат символа (Symbol Origin) |

</details>

<details>
<summary>Etch Edit · F3</summary>

| Клавиша | Действие |
| --- | --- |
| <kbd>A</kbd> / <kbd>S</kbd> | Add Connect / Slide |
| <kbd>1</kbd> / <kbd>2</kbd> / <kbd>3</kbd> | Delay Tune / Phase Tune / Fiber Weave |
| <kbd>Ctrl</kbd> + <kbd>V</kbd> | Назначение сети переходному отверстию |
| <kbd>N</kbd> | Сужение трассы (Neck) |
| <kbd>T</kbd> | Смена направления прокладки |
| <kbd>F</kbd> | Автоматическое завершение трассы |
| <kbd>W</kbd> | Перебор ширины трассы |
| <kbd>V</kbd> | Добавление переходного отверстия |
| <kbd>C</kbd> | Сглаживание трассы (Custom Smooth) |
| <kbd>Q</kbd> | Смена слоёв трассировки (Swap) |
| <kbd>Ctrl</kbd> + <kbd>R</kbd> | Удаление трасс в прямоугольной области |

</details>

<details>
<summary>Shape Edit · F4</summary>

| Клавиша | Действие |
| --- | --- |
| <kbd>B</kbd> | Ограничивающий полигон Dynamic Copper на ETCH/TOP |
| <kbd>E</kbd> | Расширение или сжатие полигона |
| <kbd>N</kbd> | Назначение сети полигону |
| <kbd>A</kbd> / <kbd>S</kbd> | Добавление / выбор полигона |
| <kbd>T</kbd> | Переключение Trim by Cursor |
| <kbd>P</kbd> | Редактор свойств объектов |
| <kbd>C</kbd> | Копирование на другие слои (Cross Copy) |

</details>

## Настройка

- [`hotkeys.ini`](hotkeys.ini) — общие сочетания в `[common]`, профили в `[placementedit]`, `[etchedit]` и `[shapeedit]`, переключатели режимов в `[mode_keys]`.
- [`layersScroll.il`](layersScroll.il) — назначения для колеса мыши и логика переключения слоёв.
- [`user_settings.ini`](user_settings.ini) — параметры среды Allegro, в том числе интерфейс, автосохранение и трассировка. Allegro читает их при запуске через `pcbenv/env`.

Например, добавьте в существующую секцию `[common]` ещё одну клавишу для **Zoom Fit**:

```ini
funckey j "zoom fit"
```

Регистр в `hotkeys.ini` важен. `j` — клавиша J, `J` — Shift + J, `~J` — Ctrl + J. Сохраняйте файл в UTF-8 и используйте одно назначение на клавишу в каждой секции.

После правок перезапустите Allegro. Чтобы перечитать `hotkeys.ini` без перезапуска, повторно загрузите [`ModeHotkeys.il`](ModeHotkeys.il). Скрипт применяет назначения в сеансе через SKILL API, поэтому при смене режимов файл `env` не перезаписывается.

## Участие в проекте

Основа набора — конфигурации Quarterblad и a-re-ja. Вклад в проект также внесли **Cuber0** и **OpenAI Codex**.

Предлагайте новые сочетания и сообщайте о проблемах через [Issues](https://github.com/Quarterblad/Allekeys/issues) или [Pull Requests](https://github.com/Quarterblad/Allekeys/pulls).

Лицензия [Mozilla Public License 2.0](LICENSE).
