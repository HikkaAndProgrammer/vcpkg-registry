vcpkg_from_github(
    OUT_SOURCE_PATH SOURCE_PATH
    REPO HikkaAndProgrammer/fluxmt
    REF f90059ac40f1518e706a4d7f54a2b1e54d5a0101
    SHA512 0fa3eeaf4dfec0d608db2323731626050a812e25be436997295edc3cd9a2339fdfe3ac83a1f6fafd908fef4f43c5a0da588e733b2f3188ac0ae6223b71a0f02a
    HEAD_REF master
    PATCHES
        fix-package-config.patch
)

vcpkg_check_features(OUT_FEATURE_OPTIONS FEATURE_OPTIONS
    FEATURES
        psql   FLUXMT_BUILD_PSQL
        sqlite FLUXMT_BUILD_SQLITE
        valkey FLUXMT_BUILD_VALKEY
)

vcpkg_cmake_configure(
    SOURCE_PATH "${SOURCE_PATH}"
    OPTIONS
        ${FEATURE_OPTIONS}
        -DFLUXMT_INSTALL=ON
        -DFLUXMT_BUILD_TESTS=OFF
)

vcpkg_cmake_install()
vcpkg_cmake_config_fixup(CONFIG_PATH lib/cmake/fluxmt)

file(REMOVE_RECURSE
    "${CURRENT_PACKAGES_DIR}/debug/include"
    "${CURRENT_PACKAGES_DIR}/debug/share"
)

vcpkg_install_copyright(FILE_LIST "${SOURCE_PATH}/LICENSE.txt")
