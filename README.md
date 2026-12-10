# Что мне делать? :-)

## Shared Goals Repository Map

> [!NOTE]
> Read the repositories in this order when you need the whole system context:
>
> 1. [shared-goals/prd](https://github.com/shared-goals/prd) — product decisions, acceptance criteria, implementation contract, history, and research.
> 2. [shared-goals/instance](https://github.com/shared-goals/instance) — platform API, persistence, authentication, and backend tests.
> 3. [shared-goals/skill](https://github.com/shared-goals/skill) — Hermes skill set and local client connector for agents.
> 4. [shared-goals/text-forge](https://github.com/shared-goals/text-forge) — Markdown tooling, Obsidian helpers, publishing, inventory, and Hindsight projection.
> 5. [bongiozzo/whattodo](https://github.com/bongiozzo/whattodo) — the reference public WTD Markdown text and laptop operator workflow; a fork publishes its own site and the flow stays the same.
>
> The canonical component map lives in `shared-goals/prd`.
> 
> This repository owns the public WTD Markdown text and the laptop operator workflow around it.

Основная цель [нашего Текста](https://text.sharedgoals.ru/) — анализ и планирование деятельности, приносящей [радость и моменты счастья](https://text.sharedgoals.ru/p1-010-happiness#moments_of_happiness).

Текст — часть платформы [Shared Goals](https://github.com/shared-goals/prd): репозиторий зарегистрирован в ней как публичный манифест автора (`users.public_repo`), а платформа отвечает на `GET /api/v1/texts`.

История его появления приведена в [самом начале](https://text.sharedgoals.ru/), а описание формата и процесса, который сложился в результате, в главе [«Жизнь как Текст»](https://text.sharedgoals.ru/p2-200-text#word).

Текст создаётся в [концепции Open Source](https://text.sharedgoals.ru/p2-170-opensource) и это означает, что любой желающий может создать свою версию, взяв за основу то, что уже сделано и описано.

Инструкция «Как запустить собственный Текст» с помощью [вспомогательной библиотеки text-forge](https://github.com/shared-goals/text-forge) приведена ниже.

`text-forge` — набор скриптов, которые преобразовывают Текст в разные форматы для веб сайта и электронной книги, а также подготавливает для агентов-помощников ИИ.

В локальной работе рядом с публичным Текстом может использоваться приватный файл `Compass.md`.
`Compass.md` — это личная Obsidian-заметка пользователя Shared Goals Platform: она остаётся локальной и служит рабочим контекстом для следующих шагов и коммитов Shared Goals.
Публичный WTD-текст помогает ИИ-агенту лучше понимать ценности и направления пользователя через `text-forge`, Hindsight и Hermes, а `Compass.md` связывает это понимание с текущими действиями.

Библиотека этих программных компонентов является частью [инициативы «Shared Goals» (или «Общие Цели»)](https://text.sharedgoals.ru/p2-180-sharedgoals/#us#e_case).

## Требования

Для локальной сборки потребуются:

| Инструмент | Назначение              | Установка                                                                                                      |
| ---------- | ----------------------- | -------------------------------------------------------------------------------------------------------------- |
| `make`     | Запуск команд сборки    | macOS/Linux: встроен. Windows: сначала установите [WSL](https://learn.microsoft.com/ru-ru/windows/wsl/install) |
| `pandoc`   | Сборка EPUB             | macOS: `brew install pandoc` · Linux/WSL: `apt install pandoc`                                                 |
| `uv`       | Менеджер Python-пакетов | Устанавливается автоматически через `make install`                                                             |

**Windows** — стандартный путь: установить [WSL (Windows Subsystem for Linux)](https://learn.microsoft.com/ru-ru/windows/wsl/install), после чего выполнять все команды в терминале WSL — они будут работать так же, как на Linux.

После установки зависимостей запустите:

```bash
make install   # установит uv и pandoc (если нужно), склонирует/обновит text-forge, затем зависимости проекта
```

## Локальное размещение репозиториев

По умолчанию `Makefile` в этом проекте ожидает соседние репозитории `text-forge` и `shared-goals/skill`:

```text
../text-forge
../shared-goals-skill
```

Это задаётся переменной:

```makefile
TEXT_FORGE_DIR ?= ../text-forge
SHARED_GOALS_SKILL_DIR ?= ../shared-goals-skill
```

Если `text-forge` расположен в другом месте, можно переопределить путь при запуске:

```bash
make books TEXT_FORGE_DIR=/path/to/text-forge
```

Тот же паттерн используется для задачи `make ingest` (предпросмотр по умолчанию, `APPLY=yes` — реальная запись в Hindsight).

Область ингеста задаётся переменными одной цели — не отдельными целями на каждый
случай:

```bash
make ingest                          # после последнего ингеста (охват по умолчанию)
make ingest HEADS=3                  # HEAD~3..HEAD
make ingest AFTER=origin/main        # после указанного ref
make ingest COMMIT=1a2b3c4         # один коммит (parent..commit)
make ingest CHAPTER=p2-200-text    # одна глава
make ingest CHAPTER=p2-200-text SECTION=word  # одна секция главы
make ingest FULL=yes               # весь корпус (редко)
make ingest APPLY=yes              # писать вместо предпросмотра
```

Один вызов — один охват; проверка допустимости комбинаций живёт в скрипте
`text-forge`: отказ печатает грамматику прямо в терминал, так что неверная
комбинация сама объясняет, что можно сочетать.

`make install` сам клонирует `text-forge` в `../text-forge` и `shared-goals/skill` в `../shared-goals-skill`, если их там ещё нет, и обновляет (`git pull --ff-only`), если они уже склонированы — так что после обновлений достаточно повторно выполнить `make install`, вручную делать `git pull` в соседних репозиториях не требуется.

## Инструкция создания собственного Текста

Если у Вас ещё нет учётной записи GitHub, её потребуется создать.

При регистрации оставьте тип Вашей учётной записи Public и не переключайте его в Private.
Иначе создаваемые Вами проекты будут по умолчанию закрытыми и наш Текст не получится переиспользовать.

**Создать свой Текст просто**

![Создать свой Текст просто](https://text.sharedgoals.ru/img/github_fork.gif)

Попробуйте нажать кнопку Fork, оставив другие поля по умолчанию.

Спустя пару секунд будет создан Ваш персональный, новый, независимый, но связанный с нашим и уже готовый к запуску проект.

Для того, чтобы «вдохнуть жизнь» в Текст, для того, чтобы он начал автоматически публиковаться при внесении изменений, нужно сделать всего 2 действия.

**Включить публикацию проекта**

![Включить публикацию для проекта](https://text.sharedgoals.ru/img/github_publish.gif)

В настройках проекта (Settings) зайти в раздел Pages (Страницы) и выбрать публикацию этих страниц с помощью автоматизированных процессов — «Deploy Github Actions».

GitHub Actions — это такие программы (скрипты), которые автоматически запускаются каждый раз, когда возникает какое-то событие.
Например, вносится изменение в Текст.

Actions эти уже настроены, работают в нашем проекте и были скопированы в Ваш при создании Fork.
И так как наши проекты пока ничем не отличаются — эти действия будут работать точно также и для Вашего.

**Разрешить исполнение Actions**

![Разрешить исполнение Actions](https://text.sharedgoals.ru/img/github_actions.gif)

Чтобы вдохнуть жизнь в пока ещё неактивный Текст, выберите в верхнем меню раздел Actions и нажмите там кнопку Enable.

Если Вы читаете и пишете код, то имеет смысл полюбопытствовать — оценить процесс сборки Текста и предложить улучшение — буду благодарен.
Но этого базово не требуется — он уже работает.

В принципе — всё!

Все необходимые действия сделаны и дальше процесс публикации должен работать автоматически.

Текст можно редактировать и сохранять прямо в браузере.
Например, изменить первую страницу Приветствия в файле text/index.md.

После изменения автоматически запускается Action, который:

- [Скачает из облака и развернёт образ открытой операционной системы Linux Ubuntu](https://text.sharedgoals.ru/p2-170-opensource.md#saas),
- Установит на неё [открытое программное обеспечение MkDocs, Pandoc](https://text.sharedgoals.ru/p2-200-text#mkdocs),
- Обработает Ваш Текст,
- Соберёт из него веб сайт,
- Сверстает электронную книжку в формате EPUB,
- И всё это опубликует в Интернет.

**Автоматический процесс сборки Текста**

![Автоматический процесс сборки Текста](https://text.sharedgoals.ru/img/github_build.gif)

Весь этот процесс можно наблюдать в разделе Actions уже Вашего проекта.

Также потребуется персонализировать несколько свойств уже Вашего проекта:

**mkdocs.yml:**

- [x] site_name: Поправить организацию-издателя, в моём случае — «Общие Цели», можно и оставить;
- [x] site_url: можно изменить позже, если планируете использовать собственный домен — укажите его;
- [x] site_author, copyright, site_description: очевидные значения;
- [x] repo_url: ссылка на проект в github, которая получился после создания Fork;
- [x] repo_name: что будет написано в ссылке на него;
- [x] extra/social/link: ссылка на Вашу ленту, канал, группу или просто контакт;
- [x] nav: Сделать свой список частей и глав в содержании или просто добавить свою главу;

А дальше удалять всё лишнее (или оставить) из папки text/ru и писать свой Текст в файлах, которые оставили в оглавлении nav.

Если изменение вызывает затруднение — просто оставьте как есть.
Позже придёт понимание, и Вы сможете вернуться к этой настройке.

Главное начать писать свой Текст в файлах папки text/ru.

Базовый формат разметки Markdown довольно прост и получил широкое распространение.
В нашем проекте он существенно расширен с помощью библиотек [Python Markdown](https://python-markdown.github.io), [PyMdown Extensions](https://facelessuser.github.io/pymdown-extensions/) и [других расширений MkDocs for Material](https://squidfunk.github.io/mkdocs-material/setup/extensions/).
Тут есть поддержка таблиц, цитат, сносок, формул, диаграмм, предупреждений, примечаний и многого другого.
Вероятно, это самый богатый ассортимент возможностей оформления Текста.

Однако в процессе написания нашего Текста возникла потребность определить новые специфичные блоки — такие как ситуации из жизни, определения, музыкальные вставки.

Технологическая платформа позволила определить такие типы — полный список Вы также найдёте в файле `mkdocs.yml`.

Примеры блоков:

```md
/// abstract | Притча

Текст примера, истории или притчи.

///

/// situation

Ситуация из жизни.

///

/// note

Важное дополнение, сделанное позже написания основного текста.

///

/// quote

Текст цитаты.

[Автор](https://quote.url){ .author }

///

```

## Редактирование в Obsidian

[Obsidian](https://obsidian.md) — самый известный редактор для Markdown.
С помощью плагина [Templater](https://github.com/SilentVoid13/Templater) можно настроить быструю вставку блоков и ссылок и горячие клавиши.

![Редактирование в Obsidian](https://text.sharedgoals.ru/img/obsidian.gif)

**Настройка Obsidian одной командой**

```bash
make obsidian
```

Команда выполняет следующие шаги (пропуская уже выполненные):

1. Скачивает актуальную версию плагина Templater в `.obsidian/plugins/templater-obsidian/`.
2. Прописывает пути для шаблонов и скриптов:
   - шаблоны: `obsidian/templates`
   - скрипты: `obsidian/scripts`
3. Добавляет Templater в список активных плагинов (`.obsidian/community-plugins.json`).
4. Устанавливает горячие клавиши в `.obsidian/hotkeys.json` (существующие настройки не затираются, недостающие — дописываются).

После запуска перезапустите Obsidian.

**Горячие клавиши**

| Сочетание | Действие |
|---|---|
| `Mod+Shift+B` | Вставить смысловой блок (`abstract`, `quote`, `situation`, `rule`, `music`, `define`, `details`) |
| `Mod+Shift+L` | Вставить внутреннюю ссылку на заголовок из `text/` |
| `Mod+Shift+I` | Вставить изображение |

> `Mod` — это `Cmd` на macOS и `Ctrl` на Windows/Linux.

Если перед вызовом команды выделен текст, он будет подставлен в поле содержимого блока по умолчанию.

## Shared Goals Compass

Публичный репозиторий WTD и приватный `Compass.md` работают как две Markdown-заметки одного пользователя:

- WTD (`text/`) — публичный рефлексивный Текст, который публикуется и проецируется в Hindsight через `make ingest`.
- `Compass.md` — приватная локальная заметка Obsidian для текущих задач, следующих шагов и коммитов Shared Goals.

Настройте локальное подключение к Shared Goals Platform:

```bash
cp .env.example .env
# затем отредактируйте .env под свой ноутбук и Obsidian vault
```

Минимальные переменные:

```dotenv
SHARED_GOALS_API_BASE_URL=http://localhost:8016
SHARED_GOALS_AGENT_KEY_ID=example-agent-key
OBSIDIAN_VAULT_PATH="/Users/example/Library/Mobile Documents/iCloud~md~obsidian/Documents/Internal"
```

Ничего не обязательно редактировать руками: `make install` спросит недостающие значения интерактивно и сохранит их в `.env` (см. «Публичная и приватная части»).

После этого можно обновить приватный `Compass.md` из платформы:

```bash
make compass-update
```

Команда вызывает коннектор из `shared-goals/skill`. Сгенерированная секция `Compass.md` ровно одна: `## Shared Goals` — она перезаписывается из платформы. Весь остальной контент заметки (преамбула, `## Quick Tasks` и любые пользовательские секции) сохраняется дословно при каждом обновлении; при первой генерации файла создаётся пустая `## Quick Tasks`.

Отмеченные `[x]` пункты коннектор предложит записать как коммиты (интерактивно, с подтверждением). Новая строка, вставленная вручную под целью в `## Shared Goals` — с чекбоксом или без, — будет предложена к добавлению в next steps цели (planning-коммит: `kind=planning`, пустой `done`, минута по умолчанию); при отказе строка переезжает в `## Quick Tasks` и не теряется.

На этом всё!

## Публичная и приватная части

!!! rule "Что принадлежит чему"

    Этот репозиторий — Текст и make-обвязка вокруг него. Логика проверки
    грамматики, ингеста в память и онбординга интеграции живёт не здесь: в
    `text-forge` (сборка, грамматика, ингест) и в скилле `shared-goals`
    (коннектор платформы). Цели Makefile — тонкие вызовы к этим репозиториям,
    поэтому обновление логики приходит вместе с `make install` (он делает
    `git pull --ff-only` в обоих соседних каталогах) и не требует правок здесь.
    Правило: разбор make-аргументов и политика рабочего места (какой раннер,
    какой банк, писать или показать preview) остаются здесь; проверка допустимости
    комбинаций — там, где живут флаги. Поэтому `make ingest` передаёт охват
    флагами, а отказ «два охвата разом» печатает wrapper — той же грамматикой
    он и отвечает. Исключение — различение аргумента
    `make grammar <arg>` (путь или ref): его делает Makefile, потому что только
    он знает, какие файлы существуют в рабочем каталоге.

Система состоит из двух частей, и обе живут в Obsidian:

- **Публичная часть** — клон этого репозитория: ваш Текст, Makefile и CI/CD. Это рабочий каталог: Obsidian с терминальным расширением + git. Содержимое публикуется и видно всем.
- **Приватная часть** — отдельный Obsidian vault с личными заметками и задачами, включая `Compass.md`. Он не публикуется никогда.

`make install` связывает части — интерактивно и только по явному согласию. Если в `.env` ещё не настроена интеграция с платформой Shared Goals, установка спросит:

```
Настроить интеграцию с платформой Shared Goals? [y/N]
```

При согласии спросит три обязательных значения — URL платформы, agent key id и путь к приватному vault — и сохранит их в `.env`. Отказ — честный skip: репозиторий полноценно живёт и без интеграции. Повторный `make install` на настроенной машине вопросов не задаёт.

При настроенной интеграции `make install` также ставит (или обновляет) профиль терминала **«Shared Goals»** в конфиг Terminal-плагина приватного vault — для этого нужен публичный плагин [Terminal](https://github.com/polyipseity/obsidian-terminal) из community plugins. Профиль пишется в `<vault>/.obsidian/plugins/terminal/data.json`; чужие профили и остальные настройки плагина не трогаются, первая установка оставляет рядом резервную копию `data.json.bak`. Профиль можно переустановить отдельно:

```bash
make shared-goals-profile
```

После установки **перезапустите Obsidian** — плагин читает свой конфиг при старте. Запуск: палитра команд → терминал с профилем «Shared Goals»: интерактивный `make compass-update` прямо в окне приватного vault.

[![Built with Material for MkDocs](https://img.shields.io/badge/Material_for_MkDocs-526CFE?style=for-the-badge&logo=MaterialForMkDocs&logoColor=white)](https://squidfunk.github.io/mkdocs-material/)

[![Ask DeepWiki](https://deepwiki.com/badge.svg)](https://deepwiki.com/bongiozzo/whattodo)
