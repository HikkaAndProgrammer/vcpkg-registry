vcpkg_from_github(
    OUT_SOURCE_PATH SOURCE_PATH
    REPO valkey-io/libvalkey
    REF "${VERSION}"
    SHA512 d33b98bdb36acb4f85843b54429d3cd398dc79e28a50a7fa0b4601b36bd328e3b9dcbd9dfbe6f41c4803bdbafe3dfd246dd4f569ac9fc5260f877556f04a4e09
    HEAD_REF main
)

vcpkg_cmake_configure(
    SOURCE_PATH "${SOURCE_PATH}"
    OPTIONS
        -DDISABLE_TESTS=ON
        -DENABLE_EXAMPLES=OFF
)

vcpkg_cmake_install()
vcpkg_cmake_config_fixup(PACKAGE_NAME valkey CONFIG_PATH lib/cmake/valkey)
vcpkg_fixup_pkgconfig()

file(REMOVE_RECURSE
    "${CURRENT_PACKAGES_DIR}/debug/include"
    "${CURRENT_PACKAGES_DIR}/debug/share"
)

vcpkg_install_copyright(FILE_LIST "${SOURCE_PATH}/COPYING")
