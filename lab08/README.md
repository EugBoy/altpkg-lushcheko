# ЛР8. Адаптация к окружению при сборке

Make исполняет правила сборки, но сам не обнаруживает интерфейсы библиотек, не переносит пути установки между платформами и не порождает заголовок конфигурации. Здесь Autoscan предложил заготовку, Aclocal собрал определения макросов, Autoconf создал configure, Autoheader создал config.h.in, Automake создал Makefile.in. Команда autoreconf -vfi вызывает генераторы в нужном порядке.

Проверка initscr в ncursesw обязательна. При отсутствии dev-файлов configure завершается с диагностикой. Проверка rdsu_absent_probe и зависимость readline необязательны. Подпроект hashes требует librhash и поддерживает сборку с readline и без неё. В p11 пакет librhash-devel содержит заголовок и ссылку для компоновки, файла .pc в нём нет. Для readline pkg-config возвращает -lreadline.

| Параметры | ENABLE_KEYPAD | KEY_MARGIN |
|---|---:|---:|
| --enable-keypad --with-margin=3 | 1 | 3 |
| --disable-keypad --with-margin=5 | не определён | 5 |

В отдельном дереве сборки исходные файлы остаются без изменений. CMake и Meson также проверяют окружение и порождают файл для выбранного средства сборки. В этом проекте Autotools разделяет configure и шаблоны Automake; конечному пользователю release-архива достаточно сценария configure и стандартных инструментов сборки.

GEAR-репозиторий пакета размещён в ветке lab08-gear. Spec вызывает autoreconf, configure, make, make check и установку. Переключатель keypad передаётся rpmbuild без изменения spec.

Для проверки выполнить bash check/check-lab08.sh. Если переданы пути к двум RPM, сценарий также сверяет имена установленных файлов. Нужны компилятор, Autotools, libncursesw-devel, librhash-devel и утилита script.
