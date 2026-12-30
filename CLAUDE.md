# CLAUDE.md — Турник (трекер калистеники)

PWA-трекер калистеники для одного пользователя. Всё приложение — один файл `index.html` (HTML + CSS + vanilla JS, без библиотек и сборки). Сайт: https://seeffe.github.io/turnik/ (GitHub Pages из ветки `main`, корень). На Pixel 7 установлен как WebAPK из Chrome.

## С чего начинать сессию
1. `PROGRESS.md` — «Где мы сейчас», «В работе», «Идеи». Этого достаточно для старта.
2. Карта кода ниже — чтобы не читать `index.html` (~2000 строк) целиком. Ищи по названию функции через grep.

## Как работаем
- Автор не программист: отвечать по-русски, просто, без жаргона.
- Тёмная тема, метрическая система. Интерфейс — по-русски.
- **Данные пользователя живут только в Chrome на телефоне** (IndexedDB + резерв в localStorage). Любое изменение структуры `S` — через `migrate()` с повышением `CONFIG.schemaVersion`. Никогда не терять старые тренировки.
- Перед переустановкой ярлыка или рискованным обновлением — сделать бэкап («Данные → Экспорт JSON») в `backups/` (папка в .gitignore).
- **Репозиторий и сайт публичные.** Не коммитить личные данные: бэкапы, отчёты, вес, скриншоты с данными.
- После правок: `validatePoses()` в консоли → `[]`, ошибок в консоли нет, проверка на телефоне.
- В `PROGRESS.md` → «Сделано» — 1–3 строки на изменение. Подробности — в сообщении коммита.

## Карта `index.html`
| Что | Где искать |
|---|---|
| Стили (тёмная тема, переменные `--bg --ac …`) | `<style>` в начале |
| Вся программа: блоки, недели, упражнения, позы, разминка, заминка | объект `CONFIG` |
| Позы скелета для анимаций | `CONFIG.poseSets`, разминка — `WARM3` (3D, своя камера у каждого движения), `validateWarm()` → `[]` |
| Хранилище, миграции | `LS_KEY`, `migrate()`, `save()` |
| Решение «какая тренировка сегодня» | `decide()`, `nextPlan()`, `newSession()` |
| Экран «Перед тренировкой» | `renderPrecheck()` |
| Разминка (пошаговая, с таймером и демонстрацией) | `buildWarmup()`, `renderWarmup()`, `warmTick()`, `finishWarmup()` |
| Тренировка, подходы, отдых | `renderWorkout()`, `renderWBody()`, `workoutActs()`, `startRest()` |
| Крепатура по ходу тренировки | `changeDoms()`, `domsReplan()`, `askDoms()`, `fixDoms()` |
| Скелет (IK), изгиб спины | `solvePose()`, `spineShape()`; поля поз описаны над `poseSets` |
| Рисунок тела и мышц, цвета, кадр | `SHAPE`, `PAL`, `bodyShapes()`, `figureSVG()`, `figBox()`, `drawFigure()` |
| Плеер, «Правильно / Ошибка» | `mountPlayer()`, поля упражнения `back`, `bad` |
| Секундомер тренировки | `clockHTML()`, `startClock()` |
| Автокоррекция плана (усложнение, снижение, ранний тест, облегчение) по RPE | `autoAdjust()`, `undoAdjust()`, `S.flags.changes/log/easyNext` |
| Итог, статистика, отчёт для нейросети | `renderSummary()`, `calcStats()`, `buildReport()` |
| Звук, вибрация, экран не гаснет | `beep()`, `buzz()`, `Wake` |
| Роутинг и обработчики кнопок | `go()`, объект `ACT` + атрибуты `data-act` |

Рендер — через `innerHTML`, кнопки — `data-act="имя"` → `ACT.имя(data-arg)`. Таймеры считают по `Date.now()` (переживают сон экрана).

## Публикация
1. Поднять `CACHE` в `sw.js` (`turnik-vN` → `vN+1`), иначе телефон может взять старую версию из кэша.
2. `git commit` → `git push`.
3. Дождаться сборки: `gh api repos/seeffe/turnik/pages/builds/latest --jq .status` → `built`.
4. Сверить: `curl -s https://seeffe.github.io/turnik/index.html | sha256sum` = `sha256sum index.html`.
5. На телефоне открыть приложение с интернетом — новая версия подтянется (сначала сеть, потом кэш).

## Проверка на телефоне (USB-отладка)
```powershell
powershell -File tools\serve.ps1                       # сервер http://localhost:8765/ на корень проекта
adb reverse tcp:8765 tcp:8765                          # телефон видит ноутбук как localhost:8765
adb forward tcp:9222 localabstract:chrome_devtools_remote
node tools\phone.mjs "location.href"                   # выполнить JS во вкладке localhost:8765
powershell -File tools\shot.ps1 имя "go('home')"      # снимок экрана → tools\out\имя-s.png
```
`adb` — `%LOCALAPPDATA%\Android\Sdk\platform-tools\adb.exe`. У сайта и у вкладки localhost **разные хранилища**: тестовые данные на localhost не трогают настоящие.
