vcpkg_from_github(
    OUT_SOURCE_PATH SOURCE_PATH
    REPO EilRoviSoft/erslib
    REF v1.2.23a
    SHA512 f168c52f0df598804e99b5eb5b0950ee9a4e76a93aac39563eac0719b27aa78bf4b9c4c4ae6ad83a1e98f31ca15801896b47d49252f911de32974c752acf585f
    PATCHES
        fix-package-config.patch
)

vcpkg_check_features(OUT_FEATURE_OPTIONS FEATURE_OPTIONS
    FEATURES
        contrib        ERSLIB_BUILD_CONTRIB
        crypto         ERSLIB_BUILD_CRYPTO
        easy-ecs       ERSLIB_BUILD_EASY_ECS
        expose-general ERSLIB_EXPOSE_GENERAL
        flux           ERSLIB_BUILD_FLUX
        logging        ERSLIB_BUILD_LOGGING
        luaschema      ERSLIB_BUILD_LUASCHEMA
        modkit         ERSLIB_BUILD_MODKIT
        reflection     ERSLIB_ENABLE_REFLECTION
        web            ERSLIB_BUILD_WEB
)

vcpkg_cmake_configure(
    SOURCE_PATH "${SOURCE_PATH}"
    OPTIONS
        ${FEATURE_OPTIONS}
        -DERSLIB_INSTALL=ON
        -DERSLIB_BUILD_TESTS=OFF
        -DERSLIB_WEB_USE_BOOST_ASIO=ON
        -DCMAKE_CXX_SCAN_FOR_MODULES=OFF
)

vcpkg_cmake_install()
vcpkg_cmake_config_fixup(CONFIG_PATH lib/cmake/erslib)
vcpkg_copy_pdbs()

file(REMOVE_RECURSE
    "${CURRENT_PACKAGES_DIR}/debug/include"
    "${CURRENT_PACKAGES_DIR}/debug/share"
)

vcpkg_install_copyright(FILE_LIST "${SOURCE_PATH}/LICENSE.txt")
