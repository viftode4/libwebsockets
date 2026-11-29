#!/bin/bash
# impact harness: lws @4ceb341 + SLIME probe, NO TSan, Debug, LWS_MAX_SMP=4, SSL off; async-dns-smp x20 (+ -fd-limit, -stall variants)
set -u; cd /w
cmake -S . -B bi -G Ninja -DCMAKE_BUILD_TYPE=Debug -DLWS_WITH_MINIMAL_EXAMPLES=1 -DLWS_WITH_HTTP3=0 -DLWS_WITH_SYS_SMD=1 -DLWS_WITH_SSL=OFF -DLWS_MAX_SMP=4 -DDISABLE_WERROR=ON > /w/impact-build.log 2>&1 && cmake --build bi -j2 --target lws-api-test-async-dns-smp >> /w/impact-build.log 2>&1 || { echo BUILD-FAIL; tail -5 /w/impact-build.log; exit 1; }
B=$(find bi -name lws-api-test-async-dns-smp -type f | head -1); echo "bin $B"
for v in "" "--fd-limit-per-thread 256" "--stall"; do for i in $(seq 1 20); do
  timeout 120 $B $v > /tmp/o 2>&1; e=$?; echo "variant[$v] run $i exit $e $(grep -h SLIMEPROBE /tmp/o | head -1)"
done; done
