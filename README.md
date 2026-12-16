# Pockets • перенос между системами Hyprland

В архиве есть исходный плагин Omarchy, самостоятельный пикер GTK 4, компонент Quickshell и пример для Waybar. ADAPT-BAR.md можно передать ИИ вместе с архивом. Установка от обычного пользователя, без sudo. На исходной машине переустанавливать ничего не нужно.

## Установка на новой машине

Распакуй архив, открой терминал в Pockets. Нужны Python 3, Hyprland и hyprctl. Для двух обычных вариантов нужны PyGObject, GTK 4 и gtk4-layer-shell с typelib. На Arch это python-gobject, gtk4 и gtk4-layer-shell. Для Omarchy нужны Omarchy Shell и Lua-конфиг с o.rebind. Установщик не скачивает пакеты. Для значков нужен Nerd Font.

Выбери ОДИН вариант. Установщик сохраняет копию конфига рядом с оригиналом и добавляет блок в конец. Super+S заменит прежнее действие. Другие сочетания не меняются. Для Nix, нестандартных путей или управляемых конфигов сначала прочитай ADAPT-BAR.md. Вторым аргументом можно указать путь к действующему конфигу. Каталог установки всегда ~/.config/pockets. Если Pockets уже есть, установка остановится.

**Omarchy с Lua** (из каталога Pockets)

    python3 setup.py omarchy
    hyprctl reload
    omarchy plugin enable art.pockets --after omarchy.workspaces

**Hyprland с ~/.config/hypr/hyprland.lua**

    python3 setup.py lua
    hyprctl reload

**Классический ~/.config/hypr/hyprland.conf с текстовыми диспетчерами**

    python3 setup.py legacy
    hyprctl reload

Проверь командой `hyprctl configerrors`. Выбирай по синтаксису и доступным диспетчерам. Специально изменённые сборки могут требовать адаптации. Версии с другим IPC не гарантируются.

## Управление

Super+S открывает меню, в открытом кармане сразу прячет его. Отпусти Super, нажми клавишу. Shift + клавиша или ПКМ переносит окно. Esc закрывает пикер. В GTK есть тайм-аут 30 секунд. Раскладка стандартная физическая QWER/ASDF.

| Q Временно | W Браузер | E Медиа | R Файлы |
|---|---|---|---|
| A Telegram | S Игры | D Терминал | F Obsidian |

A и F при выборе перемещают существующее окно соответствующего приложения или запускают его. D создаёт отдельный терминал в пустом кармане. Остальные наполняются вручную. Имена special workspaces фиксированы, A использует существующий scratchpad. Проверь совпадения заранее. Для нестандартных команд и классов правь ~/.config/pockets/pockets.lua (Lua), ~/.config/omarchy/plugins/art.pockets/pockets.lua (Omarchy) или apps.json и classes в pockets (legacy). После правок Lua выполни hyprctl reload. Команды запуска должны быть доверенными.

## Импорт в собственный Quickshell

После установки lua или legacy скопируй каталог qs из архива в каталог своего QML-файла панели под именем pockets. Сохрани копию своей панели. В начале файла добавь

    import "./pockets" as Pockets

В существующий Row или RowLayout рядом с рабочими столами добавь

    Pockets.PocketsBar {
        cellSize: 24
        foreground: "#dedede"
        accent: "#edc888"
        icons: true
    }

Для вертикальной панели задай vertical: true. Без Nerd Font поставь icons: false. Цвета можно связать со своей темой. Для использования с уже активным плагином Omarchy задай omarchy: true. Компонент не запускает вторую панель. В обычном режиме меню открывает GTK, кнопки рисует QS. В каталог ~/.config/pockets/qs также устанавливается копия компонента.

## Waybar и другие панели

В режимах lua и legacy добавь путь ~/.config/pockets/waybar.json к массиву include в конфиге Waybar и строку "group/pockets" в modules-left рядом с рабочими столами. Пример использует статические буквы без динамической подсветки. Перезагрузи панель. Для других панелей доступны команды

    ~/.config/pockets/pockets
    ~/.config/pockets/pockets a
    ~/.config/pockets/pockets a send

Первая открывает пикер или скрывает карман, вторая переключает чат, третья переносит активное окно. Вместо a можно подставить любую из qwerasdf.

## Удаление установленной копии

Удали добавленные вручную импорты и кнопки панели. Для Omarchy сначала выполни `omarchy plugin disable art.pockets`. Затем

    python3 ~/.config/pockets/setup.py remove
    hyprctl reload

Удаляется только добавленный блок. Файлы сохраняются в ~/.config с суффиксом .disabled- и временем. Окна не закрываются. Этот способ относится только к установкам через setup.py.
