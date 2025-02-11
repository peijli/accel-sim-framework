export BASH_ROOT="$( cd "$( dirname "$BASH_SOURCE" )" && pwd )"

rm -rf $BASH_ROOT/nvbit_release
ln -sfn $PROJECT_ROOT/lib/nvbit_release $BASH_ROOT/nvbit_release
