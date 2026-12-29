# OpenUncensored для Intel Mac (x86_64)

Неофициальная сборка **OpenUncensored Desktop 0.1.81** (лицензия MIT) для Mac на процессорах **Intel**.
Официальный установщик `openuncensored.com/install.sh` сразу выходит с ошибкой *«this build needs an Apple Silicon Mac (M1 or newer)»*: в релизах upstream есть только `mac-arm64.zip`. Эта сборка ставится и запускается на Intel **нативно, без Rosetta**.

🌐 **Страница проекта:** https://icareua-max.github.io/OpenUncensored-Intel/
📦 **Скачивание:** https://github.com/icareua-max/OpenUncensored-Intel/releases/latest

---

## Что это за приложение

OpenUncensored — десктопный чат и кодинг-агент на нецензурированных (abliterated) моделях: DeepSeek V4.1 Flash 1214 Uncensored, Kimi K3.1 Pro Uncensored, GLM 5.3 Flash Uncensored, Qwen4 35B Uncensored и другие.

- **Чат и агент в одном окне.** Задаёшь вопрос — отвечает; даёшь задачу — читает и правит файлы, запускает команды, показывая каждый шаг.
- **Работает через облачный API** `https://api.openuncensored.com/v1` (OpenAI-совместимый). Локально на Mac модель не запускается — считает облако, нужен интернет.
- **Ключ и оплата — без регистрации.** Ключ покупается прямо в приложении (Add credit, $5–$50) или вставляется готовый в Settings → Your key; хранится в связке ключей macOS. Переписка остаётся на Mac.
- **Агент — Codex CLI** (open source, Apache 2.0), встроен в приложение и направлен на API OpenUncensored. Стартует в папке проекта (`~/OpenUncensored` по умолчанию).
- **Интерфейс** — Electron + React, тёмная/светлая тема, модели с рейтингом OpenUncensored Score, генерация и правка картинок.

---

## Что внутри Intel-сборки

| Компонент | Откуда взят | Версия |
|---|---|---|
| Приложение (весь JS: `app.asar`) | официальный релиз [OpenUncensored/desktop v0.1.81](https://github.com/OpenUncensored/desktop/releases/tag/v0.1.81), `OpenUncensored-0.1.81-mac-arm64.zip` | 0.1.81, код не изменён |
| Electron (x86_64) | официальный [electron v45.0.0](https://github.com/electron/electron/releases/tag/v45.0.0), `electron-v45.0.0-darwin-x64.zip` | 45.0.0 |
| Codex CLI (x86_64) | npm [`@openai/codex@0.163.0-darwin-x64`](https://www.npmjs.com/package/@openai/codex/v/0.163.0-darwin-x64) | 0.163.0 |
| `marked` | npm `marked@18.1.1` | 18.1.1 |

Как это сделано: из официального arm64-архива взят `app.asar` без изменений, а arm64-бинарники (Electron Framework, helper-процессы, Codex CLI) заменены на официальные x86_64-сборки **тех же версий**; заново собрана только упаковка (electron-builder 26.18.0, ad-hoc подпись). В бандле 43 исполняемых файла Mach-O — все `x86_64`, ни одного arm64.

### Контрольные суммы

| Файл | SHA-256 |
|---|---|
| `OpenUncensored-0.1.81-mac-x64.zip` (эта сборка) | `3bfe6bc0964663693dc19203617448a24ef33bae9b499d1b659bdb152c85cdcf` |
| `OpenUncensored-0.1.81-mac-arm64.zip` (официальный) | `9c1948f2b41bdc5591f71df26ef248f5896dffe977ef29d0119c3f280224dd92` |
| `electron-v45.0.0-darwin-x64.zip` (совпадает с `SHASUMS256.txt` Electron) | `7877c282e74a52f8d87949536a25735cf9982de1265b544c9cd258dd14eff4de` |
| `@openai/codex@0.163.0-darwin-x64.tgz` (npm shasum) | `bf9340c20f936af455c5c68619557db9166a169c` |

---

## Установка

### Вариант 1 — одной командой (рекомендуется)

В Терминале:

```sh
curl -fsSL https://raw.githubusercontent.com/icareua-max/OpenUncensored-Intel/main/install.sh | sh
```

Скрипт проверит, что Mac на Intel, скачает последний релиз, сверит SHA-256, положит `OpenUncensored.app` в `/Applications` (или `~/Applications`), снимет карантин и откроет приложение.

### Вариант 2 — вручную

Скачай `OpenUncensored-0.1.81-mac-x64.zip` со страницы релизов и выполни:

```sh
/usr/bin/ditto -x -k OpenUncensored-0.1.81-mac-x64.zip out
cp -R out/OpenUncensored.app /Applications/
xattr -dr com.apple.quarantine /Applications/OpenUncensored.app
open /Applications/OpenUncensored.app
```

Приложение подписано ad-hoc (как и официальное), не нотаризовано Apple — поэтому карантин нужно снять командой `xattr`, иначе macOS скажет «не удалось проверить разработчика».

---

## Проверено на реальной машине

- MacBook Pro 15" 2018, Intel Core i9-8950HK, 32 ГБ, macOS 15.6 (x86_64).
- `OpenUncensored.app` 0.1.81 запускается, окно и настройки открываются, в настройках отображается `v0.1.81`.
- Список моделей загружается с живого API OpenUncensored (десятки моделей, TOP MODELS / MORE MODELS).
- Встроенный Codex CLI x64 запускается: `codex-cli 0.163.0`.
- Подпись бандла валидна: `codesign --verify --deep --strict` — OK.

---

## Обновления

- Встроенная кнопка **Check for updates** в Intel-сборке ничего не скачивает: она ищет в релизах upstream файл `…-mac-x64.zip`, которого у OpenUncensored нет, и тихо остаётся в покое. Зато официальное arm64-обновление не сможет подменить Intel-сборку.
- Новые Intel-сборки публикуются в этом репозитории. Чтобы обновить приложение, просто запусти установщик ещё раз:

```sh
curl -fsSL https://raw.githubusercontent.com/icareua-max/OpenUncensored-Intel/main/install.sh | sh
```

---

## Как собрать самому

Нужны: Intel Mac (или любой Mac с Node.js), curl, git.

```sh
# 1. Официальный релиз upstream (app.asar 0.1.81)
curl -fL -o arm64.zip https://github.com/OpenUncensored/desktop/releases/download/v0.1.81/OpenUncensored-0.1.81-mac-arm64.zip
shasum -a 256 arm64.zip   # 9c1948f2b41bdc5591f71df26ef248f5896dffe977ef29d0119c3f280224dd92
ditto -x -k arm64.zip arm && npx @electron/asar extract arm/OpenUncensored.app/Contents/Resources/app.asar app-src

# 2. Собрать из app-src (dist/, electron/, package.json 0.1.81) с зависимостями под x64
#    electron 45.0.0, electron-builder 26.18.0, @openai/codex 0.163.0, marked 18.1.1
cd app-src
npm install --os=darwin --cpu=x64     # поставит codex-darwin-x64
npx electron-builder --mac --x64 --publish never
# → release/OpenUncensored-0.1.81-mac-x64.zip
```

Конфиг electron-builder — из `package.json` upstream (секция `build`), с заменой arch на `x64` и распаковкой `electron/image-tool.cjs`, `plain-path.cjs`, `video-tool.cjs`, `web-tool.cjs` и `node_modules/@openai/codex-darwin-*/**` (как в оригинале).

---

## Лицензия и происхождение

- OpenUncensored Desktop — **MIT**, © 2026 PrimeFlops, Inc. Код приложения не изменён; `LICENSE` и `THIRD_PARTY_NOTICES.md` лежат внутри приложения и в этом репозитории.
- Electron — MIT, Codex CLI — Apache 2.0, `marked` — MIT. Уведомления — в `THIRD_PARTY_NOTICES.md`.
- Upstream: https://openuncensored.com · https://github.com/OpenUncensored/desktop
- Эта сборка не связана с OpenUncensored и сделана сообществом для владельцев Intel Mac.
