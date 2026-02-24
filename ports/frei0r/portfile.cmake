# Frei0r plugins are MODULEs, not SHARED libs. CMake installs MODULE dlls to
# LIBRARY DESTINATION by design. Since they are loaded dynamically (via dlopen/LoadLibrary)
# and not linked against, they don't need to be in the RUNTIME (bin) directory on Windows
# See https://discourse.cmake.org/t/module-library-is-installed-to-library-instead-of-runtime/8388
set(VCPKG_POLICY_ALLOW_DLLS_IN_LIB enabled)

vcpkg_from_github(
    OUT_SOURCE_PATH SOURCE_PATH
    REPO dyne/frei0r
    REF "v${VERSION}"
    SHA512 3d656a987ad1f1ca4c76ef509e7cb85f8c74ccbb241e500f610704b96aaa7f8f770df97f7fb3e6192b3ba6b23259db577e16c6fef810f0a723c4966e7eeed492
    HEAD_REF master
    PATCHES
        fix-math-define.patch # https://github.com/dyne/frei0r/pull/249
        improve-deps-control.patch # https://github.com/dyne/frei0r/pull/250
)

vcpkg_check_features(
    OUT_FEATURE_OPTIONS FEATURE_OPTIONS
    INVERTED_FEATURES
        cairo   WITHOUT_CAIRO
        opencv  WITHOUT_OPENCV
)

vcpkg_cmake_configure(
    SOURCE_PATH "${SOURCE_PATH}"
    OPTIONS
      ${FEATURE_OPTIONS}
      -DWITHOUT_GAVL=ON
)

vcpkg_cmake_install()

vcpkg_copy_pdbs()
vcpkg_fixup_pkgconfig()

file(REMOVE_RECURSE "${CURRENT_PACKAGES_DIR}/debug/include")

vcpkg_install_copyright(FILE_LIST "${SOURCE_PATH}/COPYING")
