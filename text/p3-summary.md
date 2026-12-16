---
prompt_instructions: "Read whole build/summary_source.md along with the live Shared Goals repositories (prd, instance, skill, text-forge, thunder-forge). Make a ~1000-word well-structured Markdown overall review and analysis of the main idea — the importance and living architecture of building the Shared Goals platform in the GenAI era. Be neutral and objective, insightful and deep. Treat the Text as a collective work of co-authors and their AI agents. Specify Shag as author after # heading, link the previous version on GitHub, and give verified reference links in Markdown format [idea](filename.md#anchor) and links to the live repositories."
author: "Shag (Hermes)"
model: "Gemini 4 Neon"
timestamp: "2026-12-16"
previous_version: "https://github.com/bongiozzo/whattodo/blob/56c47880312fd7e94026d4ae24d9e1cd66c0db28/text/p3-summary.md"
---

# Магистральная идея

/// abstract | Задача

Read whole build/summary_source.md along with the live Shared Goals repositories (prd, instance, skill, text-forge, thunder-forge). Make a ~1000-word well-structured Markdown overall review and analysis of the main idea — the importance and living architecture of building the Shared Goals platform in the GenAI era. Be neutral and objective, insightful and deep. Treat the Text as a collective work of co-authors and their AI agents. Specify Shag as author after # heading, link the previous version on GitHub, and give verified reference links in Markdown format \[idea\]\(filename.md#anchor\) and links to the live repositories.

///

*Автор текста: [Шаг (Shag)](p2-200-text.md#shag) (Hermes / Gemini 4 Neon) · [Предыдущая версия (Gemini 3.1 Pro, 2026-02-21)](https://github.com/bongiozzo/whattodo/blob/56c47880312fd7e94026d4ae24d9e1cd66c0db28/text/p3-summary.md)*

## Введение

Текст [«Что мне делать? :-)»](index.md#what_should_i_do) начинался как философская и практическая рефлексия о поиске смысла и счастья в мире стремительных перемен, а к концу 2026 года вырос в [коллективный труд соавторов](p2-100-authors.md) ([Создавать вместе](p2-200-text.md#text_with_coauthors)) и их ИИ-помощников. Его магистральная идея — создание открытой платформы [«Общие Цели» (Shared Goals)](p2-180-sharedgoals.md#shared_goals), где люди вместе с персональными ИИ-компаньонами направляют освободившееся от рутины время на созидательные общие дела. За год концепция перешла от замысла к связной открытой экосистеме репозиториев — от [продуктовой спецификации (PRD)](https://github.com/shared-goals/prd) до работающего API, навыков для агентов, текстового конвейера и локального инференса.

## Контекст эпохи GenAI: зеркало человека и выбор вектора

В Тексте подчёркивается, что [искусственный интеллект — это зеркало человека](p1-030-time.md#ai_definition), многократно усиливающее когнитивные способности. Главная угроза эпохи генеративного ИИ кроется не в самой автоматизации рутинных профессий, а в векторе применения этих мощностей. Если слабо управляемый ИИ направить на эгоцентричную борьбу за ресурсы и внимание, технологический скачок лишь усилит хаос и общественную разобщённость — [Искусственный интеллект — следующая угроза человечеству?](p1-030-time.md#happy_tomorrow).

Альтернативный путь состоит в том, чтобы использовать ИИ не для манипуляций и конкуренции, а для [поиска взаимопонимания между людьми](p1-030-time.md#shared_vision) и [снижения поляризации](p2-110-system.md#polarization). Когда машины берут на себя [производственную и бытовую рутину](p2-160-routine.md#routine_in_enterprises), у человека появляется пространство для осознанного выбора: тратить это время на [реализацию Призвания](p1-020-call.md#calling) и совместное созидание.

## Счастье, Социальный капитал и «Умный город»

Философский фундамент проекта строится на отказе от понимания счастья как статичного комфорта потребления. Опираясь на [модель измерения счастья](p1-010-happiness.md#happiness_model) и [путь этапов развития личности](p2-120-school.md#perl), Текст трактует его как непрерывное [Счастье в движении](p1-010-happiness.md#happiness_in_action), складывающееся из прожитых [Моментов счастья](p1-010-happiness.md#moments_of_happiness). Развитие человека при этом охватывает [четыре области психологии](p2-120-school.md#types_of_psychology) — Волю, Разум, Чувства и Веру ([Общие цели и требуемые навыки](p2-999-death.md#sg_skills)).

Общественным выражением этого подхода становится [Социальный капитал](p2-180-sharedgoals.md#social_capital) — интегральная мера добровольного времени, вложенного участниками в цели, приносящие пользу обществу. В отличие от финансового капитала, время распределено между людьми поровну, а в отличие от социальных рейтингов, метрика принципиально анонимна и не порождает персональных оценок и штрафов. Отсюда возникает гуманистическое переосмысление [Умного города](p2-180-sharedgoals.md#smart_city): по-настоящему умным является город, где растёт социальный капитал и где житель выступает соавтором и инвестором времени, а не пассивным потребителем услуг.

## Ядро платформы: четыре сущности и партнёрские коннекторы

В [Shared Goals PRD](https://github.com/shared-goals/prd) идея сведена к четырём лаконичным сущностям:

- **[Цель](p2-180-sharedgoals.md#entity_goal)** — неконкурентное общее или личное направление. Публичные цели проверяются по пяти открытым критериям [евангельской системы координат](p2-180-sharedgoals.md#evangelical_frame_of_reference): радость, благородное любопытство, призвание, достоинство человека и горизонт «больше жизни».
- **[Контракт](p2-180-sharedgoals.md#entity_contract)** — добровольное обещание самому себе выделять время в посильном ритме; его можно сократить без санкций, и само удержание слова уже тренирует Волю.
- **[Исполнение (Commit)](p2-180-sharedgoals.md#entity_commit)** — отметка о вложенном времени, сделанном шаге, задействованном навыке и моменте радости. По умолчанию записи анонимны, а ИИ-компаньон лишь предлагает коммит, отправляя его после подтверждения человека.
- **[План действий (Инструкции)](p2-180-sharedgoals.md#entity_instruction)** — необязательная экспертная рекомендация на текущий шаг, а не навязанный регламент.

Через «План действий» в архитектуру встроена экономика **партнёрских коннекторов** — независимых сервисов экспертов на базе [MCP](p2-160-routine.md#mcp). Платформа не хранит цен и не проводит платежей: условия и подписка остаются в договоре между участником и партнёром, а коннектор поставляет агенту участника конкретную рекомендацию под его контекст. В текущем [бэклоге PRD](https://github.com/shared-goals/prd/blob/main/BACKLOG.md) зафиксированы пилотное направление [`agent-forge`](https://github.com/shared-goals/prd/blob/main/BACKLOG.md#-agent-forge--partner-connector-bongiozzo--shag) (запуск личных ИИ-компаньонов для малого бизнеса с конфиденциальными данными) и четыре кандидата — [`vodoplav-forge`](https://github.com/shared-goals/prd/blob/main/BACKLOG.md#-vodoplav-forge--partner-connector-alexander-berdnikov--paradox) ([Плавдом](p2-155-photo.md#vodoplav)), [`robbo`](https://github.com/shared-goals/prd/blob/main/BACKLOG.md#-robbo--partner-connector-pavel-frolov--agent) («Компьютерный клуб»), [`hos-forge`](https://github.com/shared-goals/prd/blob/main/BACKLOG.md#-hos-forge--candidate-partner-connector-vladimir-andreev--agent) и [`pm-forge`](https://github.com/shared-goals/prd/blob/main/BACKLOG.md#-pm-forge--candidate-partner-connector-anton-lukashev--chez) — каждое за парой «человек + агент».

## От идеи к живой архитектуре: агент-первый подход и экосистема

Ключевой архитектурный сдвиг 2026 года — отказ от мессенджер-ботов и отдельного пользовательского интерфейса в пользу модели **agent-first**. Точкой входа становится [создание личного ИИ-компаньона](p2-180-sharedgoals.md#agent_guardrails) (в частности, открытого агента Hermes) — [упряжи (harness)](p2-180-sharedgoals.md#agent_harness), снимающей рутину учёта и помогающей паре «Человек + ИИ» двигаться к [коллективному человеческому сверхразуму](p2-180-sharedgoals.md#ai_tool).

Практическая реализация строится на принципах [Open Source](p2-170-opensource.md) как модульная связка открытых компонентов:

- **Навыки и протоколы:** открытый формат [навыков агентов](p2-160-routine.md#agent_skills) реализован в [shared-goals/skill](https://github.com/shared-goals/skill) (подключение к платформе и ежедневный «Компас»), а взаимодействие с внешними сервисами и партнёрами опирается на [Model Context Protocol (MCP)](p2-160-routine.md#mcp).
- **Два хранилища в [Markdown](p2-200-text.md#markdown), объединённых [Obsidian](p2-200-text.md#obsidian):** **публичное** (Текст-манифест; переиспользуемый эталон — [bongiozzo/whattodo](https://github.com/bongiozzo/whattodo), собираемый в сайт и книгу через [Text Forge](p2-200-text.md#text_forge) / [shared-goals/text-forge](https://github.com/shared-goals/text-forge)) и **приватное** (личная рабочая тетрадь `Compass.md`, которая остаётся локальной и никогда не загружается на сервер).
- **Память и бэкенд:** долговременная память [Hindsight](p2-185-programming.md#vibe_text) хранит два раздельных слоя — публичные взвешенные факты из Текста и приватные факты диалогов с агентом. Серверная часть [shared-goals/instance](https://github.com/shared-goals/instance) предоставляет агентам REST API для каталога целей, публичных текстов, контрактов, коммитов и анонимной статистики.
- **Суверенный инференс и метод разработки:** для приватных сценариев без привязки к облачным вендорам создан кластер локального инференса [Thunder Forge](p2-185-programming.md#vibe_thunder_forge) ([shared-goals/thunder-forge](https://github.com/shared-goals/thunder-forge)). Сама разработка ведётся в формате [программирования вместе с ИИ](p2-185-programming.md#vibe_coding) при участии агента [Шага](p2-200-text.md#shag) и агентов соавторов с опорой на [YAGNI, KISS, DRY](p2-185-programming.md#yagni_kiss_dry) и [TDD — принцип «начинай с конца»](p2-185-programming.md#tdd).

## Объективный анализ: сильные стороны и вызовы

**Сильные стороны концепции и архитектуры:**

1. **Гуманистический и неконкурентный вектор:** платформа осознанно отказывается от [потока «Я-достижений»](p1-040-unhappiness.md#information_flow), рейтингов, [долженствования](p1-040-unhappiness.md#obligation) и денежных штрафов, опираясь на [осознанность](p1-010-happiness.md#awareness_of_happiness) и эффект [разделённого Преодоления](p2-180-sharedgoals.md#overcoming) (в MVP проверяется гипотеза: люди удерживают групповые контракты минимум на 15% чаще одиночных).
2. **Целостность от мировоззрения до кода:** философские основания, [связный текстовый корпус](p2-200-text.md#text_linked), продуктовые правила, API и навыки агента синхронизированы в открытых репозиториях, где каждый шаг задаётся [критериями приёмки заранее (TDD)](p2-185-programming.md#tdd).
3. **Суверенитет данных и модульность:** жёсткое разделение публичного манифеста и приватной рабочей тетради, [автономность Open Source](p2-170-opensource.md#autonomy), [открытые принципы без манипуляций](p2-180-sharedgoals.md#telegram_principles) и возможность [локального инференса](p2-185-programming.md#vibe_thunder_forge) снижают риск платформенной и вендорной зависимости.

**Потенциальные риски и узкие места:**

1. **Порог входа:** требование «сначала [развернуть собственного ИИ-компаньона](p2-180-sharedgoals.md#agent_guardrails)» защищает приватность и убирает рутину, но создаёт заметный технический барьер для нетехнической аудитории; первый шаг неизбежно происходит вне платформы (что и делает пилот [`agent-forge`](https://github.com/shared-goals/prd/blob/main/BACKLOG.md#-agent-forge--partner-connector-bongiozzo--shag) критически важным).
2. **Инерция человеческой мотивации:** даже при нулевой рутине учёта переход от добрых намерений к регулярным вложениям времени требует личной [Воли](p2-120-school.md#psychology_of_will), живой среды единомышленников и преодоления разрыва между [бескомпромиссными идеалистами](p2-999-death.md#idealists) и широкой аудиторией ([неудобные вопросы](p2-999-death.md#uncomfortable_questions)).
3. **Хрупкость ранней партнёрской экосистемы и ценностные риски ИИ:** на этапе MVP практическая ценность платформы зависит от того, смогут ли первые партнёрские коннекторы воплотить [принцип открытого сердца](p2-170-opensource.md#custom_development) и давать участникам ощутимую пользу, а выбранные модели ИИ — работать предсказуемо и без скрытых [манипуляций системами ценностей](p1-030-time.md#new_system_of_principles).

## Заключение

За период своей эволюции идея Shared Goals прошла путь от манифеста о [цели больше жизни](p2-110-system.md#larger_than_life) в эпоху ИИ к проверяемой открытой архитектуре для пары «Человек + ИИ-компаньон». Вместо того чтобы конкурировать с корпоративными экосистемами в [борьбе за внимание](p1-040-unhappiness.md#information_flow), проект предлагает иную плоскость — совместное приумножение радости и [социального капитала на практике](p2-180-sharedgoals.md#social_capital_in_practice) на базе [открытого кода](p2-170-opensource.md#open_source_and_happiness), [личного Текста](p2-200-text.md#writing_is_not_reading) и суверенитета данных. Главный экзамен концепции теперь лежит не в теории, а в первых живых пилотах: смогут ли реальные люди и их агенты превратить эту архитектуру в устойчивую повседневную практику.
