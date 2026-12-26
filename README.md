# vcpkg-registry

My git registry for [vcpkg](https://vcpkg.io/): my own libraries and triplets. The layout follows [retifrav/vcpkg-registry](https://github.com/retifrav/vcpkg-registry).

| Folder        | Contents                                                                      |
| ------------- | ----------------------------------------------------------------------------- |
| `ports/`      | `erslib`, `fluxmt`, `crow`, `mailio`, `libvalkey`                             |
| `versions/`   | vcpkg version database                                                        |
| `triplets/`   | `x64-linux-app`                                                               |
| `toolchains/` | triplet chainload toolchain: compiler from `VCPKG_APP_*_COMPILER` and `-fPIC` |
| `scripts/`    | `versions/` check                                                             |
| `tests/`      | checks that a port builds and links                                           |


## Using it in a project

vcpkg fetches ports from git on its own, but not triplets: a registry only serves `ports/` and `versions/`. So the repository also has to be on disk, the easiest way being a submodule:

```sh
git submodule add https://github.com/HikkaAndProgrammer/vcpkg-registry.git vcpkg-registry
```

`vcpkg-configuration.json` (`baseline` = `git -C vcpkg-registry rev-parse HEAD`):

```json
{
    "registries": [
        {
            "kind": "git",
            "repository": "https://github.com/HikkaAndProgrammer/vcpkg-registry.git",
            "baseline": "<commit SHA>",
            "packages": ["erslib", "fluxmt", "libvalkey", "crow", "mailio"]
        }
    ],
    "overlay-triplets": ["vcpkg-registry/triplets"]
}
```

The default registry is still set through `builtin-baseline` in `vcpkg.json`.

In `CMakePresets.json`, remove the `VCPKG_OVERLAY_TRIPLETS` line or point it to `${sourceDir}/vcpkg-registry/triplets`. `VCPKG_APP_C_COMPILER`, `VCPKG_APP_CXX_COMPILER` and `VCPKG_TARGET_TRIPLET` stay as they were.

`vcpkg.json`:

```json
{
    "name": "erslib",
    "features": ["expose-general", "reflection", "contrib", "logging", "web"]
}
```

`CMakeLists.txt`, instead of `FetchContent_Declare(erslib ...)`, `set(ERSLIB_...)` and `FetchContent_MakeAvailable(erslib)`:

```cmake
find_package(erslib CONFIG REQUIRED)
target_link_libraries(app PRIVATE erslib::core)
```

### erslib options

| CMake option                                 | Now                                          |
| -------------------------------------------- | -------------------------------------------- |
| `ERSLIB_EXPOSE_GENERAL`                      | feature `expose-general`                     |
| `ERSLIB_ENABLE_REFLECTION`                   | feature `reflection`                         |
| `ERSLIB_BUILD_X`                             | feature `x` (`easy_ecs` is named `easy-ecs`) |
| `ERSLIB_WEB_USE_BOOST_ASIO`                  | always `ON`                                  |
| `ERS_TRACE_VERBOSITY`, `ERS_TRACE_MAX_DEPTH` | set in the triplet, currently `2` and `3`    |


## crow and mailio

These replace the ports of the same name from the default registry, but only for the names listed in `packages`. A project that uses them no longer needs its own `ports/` folder or `VCPKG_OVERLAY_PORTS`.

| Port     | Difference from upstream                                                |
| -------- | ----------------------------------------------------------------------- |
| `crow`   | `body_gate` to refuse a request before its body is read; no CPM         |
| `mailio` | built as C++26                                                          |

```cmake
find_package(Crow CONFIG REQUIRED)
find_package(mailio CONFIG REQUIRED)
target_link_libraries(app PRIVATE Crow::Crow mailio::mailio)
```

## fluxmt

```json
{
    "name": "fluxmt",
    "features": ["psql", "sqlite", "valkey"]
}
```

```cmake
find_package(fluxmt CONFIG REQUIRED COMPONENTS psql)
target_link_libraries(app PRIVATE fluxmt::psql)
```

It brings `erslib` with `reflection`, `contrib` and `logging`. The `valkey` feature uses the `libvalkey` port from this registry, so `libvalkey` must be listed in `packages` too.

The port is pinned to a commit of fluxmt, which has no tags yet. To update it, change `REF` and `SHA512` and bump `port-version` (or `version-semver`), then follow the steps below with `fluxmt` instead of `erslib`.

## Updating the erslib version

1. In `ports/erslib/portfile.cmake`, change `REF` and `SHA512` (on a mismatch vcpkg prints the correct hash).
2. In `ports/erslib/vcpkg.json`, change `version` (or bump `port-version` if the erslib version is the same).
3. Check it: `tests/erslib/test.sh`.
4. Commit the port, then update `versions/` and commit again:

```sh
git commit -am "[erslib] update"
"$VCPKG_ROOT/vcpkg" x-add-version erslib --skip-formatting-check \
    --x-builtin-ports-root=./ports --x-builtin-registry-versions-dir=./versions
git commit -am "[erslib] versions"
python scripts/check-versions.py
```

5. In the project, raise `baseline` and update the submodule.

Prefer erslib tags without letters (`v1.2.24`, not `v1.2.23a`): vcpkg can only compare those.

## Adding a port

Add `ports/<name>/`, commit it, then run `x-add-version <name>` as above. In the project, add the name to `packages`.

