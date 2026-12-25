# vcpkg-registry

Мой git-registry для [vcpkg](https://vcpkg.io/): свои библиотеки и триплеты. Структура по образцу [retifrav/vcpkg-registry](https://github.com/retifrav/vcpkg-registry).

| Папка | Что в ней |
| --- | --- |
| `ports/` | порты (пока только `erslib`) |
| `versions/` | база версий vcpkg |
| `triplets/` | `x64-linux-app` |
| `toolchains/` | chainload-тулчейн триплета: компилятор из `VCPKG_APP_*_COMPILER` и `-fPIC` |
| `scripts/` | проверка `versions/` |
| `tests/` | проверка, что порт собирается и линкуется |

## Подключение в проекте

Порты vcpkg берёт из git сам, а триплеты нет: registry отдаёт только `ports/` и `versions/`. Поэтому репозиторий нужен ещё и на диске, проще всего сабмодулем:

```sh
git submodule add https://github.com/EilRoviSoft/vcpkg-registry.git vcpkg-registry
```

`vcpkg-configuration.json` (`baseline` = `git -C vcpkg-registry rev-parse HEAD`):

```json
{
    "registries": [
        {
            "kind": "git",
            "repository": "https://github.com/EilRoviSoft/vcpkg-registry.git",
            "baseline": "<SHA коммита>",
            "packages": ["erslib"]
        }
    ],
    "overlay-triplets": ["vcpkg-registry/triplets"]
}
```

Стандартный registry по-прежнему задаётся через `builtin-baseline` в `vcpkg.json`.

В `CMakePresets.json` строку `VCPKG_OVERLAY_TRIPLETS` убрать или заменить на `${sourceDir}/vcpkg-registry/triplets`. Локальная папка `triplets/` после этого не нужна. Переменные `VCPKG_APP_C_COMPILER`, `VCPKG_APP_CXX_COMPILER` и `VCPKG_TARGET_TRIPLET` остаются как были.

`vcpkg.json`:

```json
{
    "name": "erslib",
    "features": ["expose-general", "reflection", "contrib", "logging", "web"]
}
```

`CMakeLists.txt`: вместо `FetchContent_Declare(erslib ...)`, `set(ERSLIB_...)` и `FetchContent_MakeAvailable(erslib)`:

```cmake
find_package(erslib CONFIG REQUIRED)
target_link_libraries(app PRIVATE erslib::core)
```

### Опции erslib

| Было в CMake | Стало |
| --- | --- |
| `ERSLIB_EXPOSE_GENERAL` | feature `expose-general` |
| `ERSLIB_ENABLE_REFLECTION` | feature `reflection` |
| `ERSLIB_BUILD_X` | feature `x` (`easy_ecs` называется `easy-ecs`) |
| `ERSLIB_WEB_USE_BOOST_ASIO` | всегда `ON` |
| `ERS_TRACE_VERBOSITY`, `ERS_TRACE_MAX_DEPTH` | в триплете, сейчас `2` и `3` |

## Обновить версию erslib

1. В `ports/erslib/portfile.cmake` поменять `REF` и `SHA512` (vcpkg при ошибке покажет правильный хэш).
2. В `ports/erslib/vcpkg.json` поменять `version` (или поднять `port-version`, если версия erslib та же).
3. Проверить: `tests/erslib/test.sh`.
4. Закоммитить порт, затем обновить `versions/` и закоммитить ещё раз:

```sh
git commit -am "[erslib] update"
"$VCPKG_ROOT/vcpkg" x-add-version erslib --skip-formatting-check \
    --x-builtin-ports-root=./ports --x-builtin-registry-versions-dir=./versions
git commit -am "[erslib] versions"
python scripts/check-versions.py
```

5. В проекте поднять `baseline` и обновить сабмодуль.

Теги erslib лучше делать без букв (`v1.2.24`, не `v1.2.23a`): vcpkg умеет сравнивать только такие.

## Новый порт (например, fluxmt)

Добавить `ports/fluxmt/`, зависимость `erslib` прописать в его `vcpkg.json`, затем `x-add-version fluxmt`. В проекте добавить `fluxmt` в `packages`.
