#!/bin/bash
# TSan: async-dns-smp x20 on $1 (/w), write per-run tsan logs to /w/fxruns
set -u; cd /w; export CC=clang CXX=clang++
F="-fsanitize=thread -g -O1"
cmake -S . -B bt -G Ninja -DCMAKE_BUILD_TYPE=Debug -DLWS_WITH_MINIMAL_EXAMPLES=1 -DLWS_WITH_HTTP3=0 -DLWS_WITH_SYS_SMD=1 -DLWS_WITH_SSL=OFF -DLWS_MAX_SMP=4 -DDISABLE_WERROR=ON -DCMAKE_C_FLAGS="$F" -DCMAKE_EXE_LINKER_FLAGS=-fsanitize=thread -DCMAKE_SHARED_LINKER_FLAGS=-fsanitize=thread > bt.log 2>&1 && cmake --build bt -j2 --target lws-api-test-async-dns-smp >> bt.log 2>&1 || { echo BUILD-FAIL; tail bt.log; exit 1; }
B=$(find bt -name lws-api-test-async-dns-smp -type f | head -1); rm -rf fxruns; mkdir fxruns
for i in $(seq 1 20); do mkdir fxruns/run_$i; TSAN_OPTIONS="halt_on_error=0:second_deadlock_stack=1:log_path=/w/fxruns/run_$i/tsan" setarch $(uname -m) -R timeout 300 $B > fxruns/run_$i/stdout 2>&1; echo "run $i exit $?"; done
