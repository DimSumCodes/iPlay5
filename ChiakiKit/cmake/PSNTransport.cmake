# Use the same json-c and miniupnpc pins as the bundled chiaki-ng revision.
include("${CHIAKI_DIR}/cmake/JsoncExternalProject.cmake")
include("${CHIAKI_DIR}/cmake/MiniupnpcExternalProject.cmake")

set(EVENT__DISABLE_OPENSSL ON CACHE BOOL "" FORCE)
set(EVENT__DISABLE_MBEDTLS ON CACHE BOOL "" FORCE)
set(EVENT__DISABLE_TESTS ON CACHE BOOL "" FORCE)
set(EVENT__DISABLE_SAMPLES ON CACHE BOOL "" FORCE)
set(EVENT__DISABLE_BENCHMARK ON CACHE BOOL "" FORCE)
set(EVENT__DISABLE_REGRESS ON CACHE BOOL "" FORCE)
set(EVENT__LIBRARY_TYPE STATIC CACHE STRING "" FORCE)
FetchContent_Declare(libevent
	URL https://github.com/libevent/libevent/archive/refs/tags/release-2.1.12-stable.tar.gz)
FetchContent_MakeAvailable(libevent)

# Build the curl revision already pinned by chiaki-ng against the iOS mbedTLS
# targets in this build. Avoid discovering host Homebrew dependencies.
set(BUILD_CURL_EXE OFF CACHE BOOL "" FORCE)
set(BUILD_LIBCURL_DOCS OFF CACHE BOOL "" FORCE)
set(ENABLE_CURL_MANUAL OFF CACHE BOOL "" FORCE)
set(CURL_USE_PKGCONFIG OFF CACHE BOOL "" FORCE)
set(CURL_USE_OPENSSL OFF CACHE BOOL "" FORCE)
set(CURL_USE_MBEDTLS ON CACHE BOOL "" FORCE)
set(CURL_DISABLE_WEBSOCKETS OFF CACHE BOOL "" FORCE)
set(HTTP_ONLY ON CACHE BOOL "" FORCE)
foreach(option IN ITEMS CURL_USE_LIBPSL CURL_USE_LIBSSH2 CURL_USE_LIBIDN2
	USE_NGHTTP2 CURL_ZLIB CURL_BROTLI CURL_ZSTD)
	set(${option} OFF CACHE BOOL "" FORCE)
endforeach()
set(MBEDTLS_INCLUDE_DIR "${ROOT}/vendor/mbedtls/include")
set(MBEDTLS_LIBRARY mbedtls)
set(MBEDX509_LIBRARY mbedx509)
set(MBEDCRYPTO_LIBRARY mbedcrypto)
add_subdirectory("${TP}/curl" curl EXCLUDE_FROM_ALL)
