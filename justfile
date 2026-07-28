set shell := ['bash', '-ceuo', 'pipefail']

marga_build_dir := "marga/build"

rp_hostname := env_var_or_default('MARCOS_RP_HOST', '')

@default: build-marga-sim test


########################################
# Marga Sim section
########################################

# Configure the marga Verilator simulator build directory.
#
# Mirrors monarch's `configure-marga-sim` recipe: generates Ninja, builds
# in Release, and pins VERILATOR_THREADS=1 because single-threaded
# Verilator is much faster for the tests here (synchronization overhead
# dominates for a model this small, and a mismatch between build-time
# thread count and the runtime VerilatedContext default can crash the
# sim).
#
# Unlike monarch we don't override CC/CXX to zig here: monarch uses zig as
# a hermetic toolchain to cross-compile marcos_server for the Red Pitaya's
# armv7l target and keeps marga_sim on the same compiler for consistency.
# In this repo marga_sim is only ever built for the host, and RP
# cross-compilation is handled separately in `extras/`, so the system C++
# compiler is fine (and it picks up `lz4.h` from the pixi env without
# extra include-path plumbing that zig would need).
[group('Marga Sim')]
configure-marga-sim:
    #! /usr/bin/env bash
    set -euo pipefail

    mkdir -p {{marga_build_dir}}
    cd {{marga_build_dir}}

    cmake \
        -G Ninja \
        -DCMAKE_BUILD_TYPE=Release \
        -DVERILATOR_THREADS=1 \
        ../src

[group('Marga Sim')]
@clean-marga-sim:
    rm -rf {{marga_build_dir}}

[group('Marga Sim')]
build-marga-sim:
    #! /usr/bin/env bash
    set -euo pipefail

    if [ ! -f "{{marga_build_dir}}/build.ninja" ]; then
        just configure-marga-sim
    fi

    cmake --build {{marga_build_dir}}


########################################
# Tests section
########################################

# Client-side unittest suite against the marga Verilator simulator.
#
# `args` are forwarded to `python -m unittest` (e.g.
# `just test-marga-sim -k test_single_quick` to run one test).
[group('Tests')]
test-marga-sim *args: build-marga-sim
    #! /usr/bin/env bash
    set -euo pipefail

    cd client
    python -m unittest test_marga_model {{args}}

# Client-side unittest suite against a real marcos_server on a Red Pitaya.
#
# Skipped when MARCOS_RP_HOST is unset. `args` are forwarded to
# `python -m unittest`.
[group('Tests')]
test-marcos-server *args:
    #! /usr/bin/env bash
    set -euo pipefail

    if [ -z "{{rp_hostname}}" ]; then
        printf '\033[1;33mMARCOS_RP_HOST is not set, skipping marcos_server tests.\033[0m\n' >&2
        exit
    fi

    cd client
    python -m unittest test_server {{args}}

[group('Tests')]
test *args: test-marga-sim test-marcos-server
