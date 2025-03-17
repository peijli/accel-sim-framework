export BASH_ROOT="$( cd "$( dirname "$BASH_SOURCE" )" && pwd )"

rm -rf $BASH_ROOT/nvbit_release
ln -sfn $PROJECT_ROOT/lib/nvbit_release $BASH_ROOT/nvbit_release
# Accel-Sim upstream nvbit repo
# wget https://github.com/NVlabs/NVBit/releases/download/v1.7.3/nvbit-Linux-x86_64-1.7.3.tar.bz2
# tar -xf nvbit-Linux-x86_64-1.7.3.tar.bz2 -C $BASH_ROOT
# rm nvbit-Linux-x86_64-1.7.3.tar.bz2
