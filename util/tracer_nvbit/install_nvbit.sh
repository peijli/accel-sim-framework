export BASH_ROOT="$( cd "$( dirname "$BASH_SOURCE" )" && pwd )"

# GainSight: NVBit comes from the lib/nvbit_release submodule of the GainSight
# repository (https://github.com/peijli/NVBit, branch gainsight). NVIDIA's
# proprietary NVBit core (libnvbit.a and headers) is not stored in git; it is
# downloaded from the official NVBit release by fetch_nvbit_core.sh.
if [ -z "${PROJECT_ROOT:-}" ]; then
    echo "error: set PROJECT_ROOT to the root of the GainSight repository" >&2
    return 1 2>/dev/null || exit 1
fi
NVBIT_DIR="$PROJECT_ROOT/lib/nvbit_release"
if [ ! -f "$NVBIT_DIR/core/libnvbit.a" ]; then
    bash "$NVBIT_DIR/fetch_nvbit_core.sh" || { return 1 2>/dev/null || exit 1; }
fi

rm -rf $BASH_ROOT/nvbit_release
ln -sfn $NVBIT_DIR $BASH_ROOT/nvbit_release
# Accel-Sim upstream nvbit repo
# wget https://github.com/NVlabs/NVBit/releases/download/v1.7.3/nvbit-Linux-x86_64-1.7.3.tar.bz2
# tar -xf nvbit-Linux-x86_64-1.7.3.tar.bz2 -C $BASH_ROOT
# rm nvbit-Linux-x86_64-1.7.3.tar.bz2
