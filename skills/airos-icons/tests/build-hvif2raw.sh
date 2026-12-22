#!/bin/sh
# Build hvif2raw, which draws icons with the system's own renderer on a Linux
# host. Needs the air/OS source tree (github.com/airos-works/haiku) and a
# configured build directory in which libbe_build was built
# (jam -q libbe_build.so).
#	build-hvif2raw.sh <source tree> <build directory> <output>
set -e
here=$(cd "$(dirname "$0")" && pwd)
tree=$(cd "$1" && pwd)
lib="$(cd "$2" && pwd)/objects/linux/lib"
g++ -w -O1 "$here/hvif2raw.cpp" -o "$3" \
	-DHAIKU_HOST_PLATFORM_LINUX -DHAIKU_BUILD_COMPATIBILITY_H \
	-I"$tree/headers/build" -I"$tree/headers/build/os" \
	-I"$tree/headers/build/os/kernel" -I"$tree/headers/build/os/interface" \
	-I"$tree/headers/build/os/support" -I"$tree/headers/build/os/app" \
	-I"$tree/headers/build/os/storage" -I"$tree/headers/build/config_headers" \
	-L"$lib" -l:libbe_build.so -l:libroot_build.so -Wl,-rpath,"$lib"
