# Welcome to the top-level repo of Accel-Sim and AccelWattch

This repository is forked from [Accel-Sim version 1.3.0](https://github.com/accel-sim/accel-sim-framework/tree/v1.3.0) and contains the necessary components to work with the GainSight profiling framework.
Please see the [Release Notes](release-notes.md) for more details on the changes made to the original Accel-Sim framework.

> [!note]
> Please refer to the [GainSight wiki](https://github.com/peijli/gainsight/wiki/GPU-Simulation-Backend) for the most up-to-date information on how to use this specific fork of Accel-Sim. The following legacy information is provided for reference only.

## Citations

The [ISCA 2020 paper](https://conferences.computer.org/isca/pdfs/ISCA2020-4QlDegUf3fKiwUXfV0KdCm/466100a473/466100a473.pdf)
describes the goals of Accel-Sim and introduces the tool. This readme is meant to provide tutorial-like details on how to use the Accel-Sim
framework. If you use any component of Accel-Sim, please cite:

```
Mahmoud Khairy, Zhensheng Shen, Tor M. Aamodt, Timothy G. Rogers,
Accel-Sim: An Extensible Simulation Framework for Validated GPU Modeling,
in 2020 ACM/IEEE 47th Annual International Symposium on Computer Architecture (ISCA)
```

This repository also includes AccelWattch: A Power Modeling Framework for Modern GPUs. The [MICRO 2021 paper](http://paragon.cs.northwestern.edu/papers/2021-MICRO-AccelWattch-Kandiah.pdf) by Kandiah, et al. introduces AccelWattch. Please look at the [AccelWattch MICRO'21 Artifact Manual](https://github.com/accel-sim/accel-sim-framework/blob/release/AccelWattch.md) for detailed information on various AccelWattch components. For information on just running AccelWattch, please look at the AccelWattch Overview section in this read-me.
If you use any component of AccelWattch, please cite:

```
Vijay Kandiah, Scott Peverelle, Mahmoud Khairy, Amogh Manjunath, Junrui Pan, Timothy G. Rogers, Tor Aamodt, Nikos Hardavellas,
AccelWattch: A Power Modeling Framework for Modern GPUs,
in 2021 IEEE/ACM International Symposium on Microarchitecture (MICRO)
```

If you build upon this specific fork of Accel-Sim and/or other components of GainSight, please cite:

```text
Peijing Li, Matthew Hung, Yiming Tan, Konstantin Hoßfeld, Jake Jiajun Cheng, Shuhan Liu, Lixian Yan, Xinxin Wang, H.-S. Philip Wong, Thierry Tambe,
GainSight: Application-Guided Profiling for Composing Heterogeneous On-Chip Memories in AI Hardware Accelerators, arXiv:2504.14866, https://arxiv.org/abs/2504.14866
```

## Dependencies

This package is meant to be run on a modern linux distro.
Please refer to <https://github.com/peijli/gainsight/wiki/Installation> for the most up-to-date instructions on how to run GainSight's fork of Accel-Sim along with other components of GainSight.

## Overview

The code for the Accel-Sim and AccelWattch frameworks are in this repo. Accel-Sim 1.3.0 uses the
[GPGPU-Sim 4.2.1](gpu-simulator/gpgpu-sim4.md) performance model, which was released as part of the original
Accel-Sim paper. Building the trace-based Accel-Sim will pull the right version of
GPGPU-Sim 4.2.1 and the AccelWattch power model to use in Accel-Sim. AccelWattch replaces the GPUWattch power model in GPGPU-Sim 4.2.1.

There is an additional repo, [GPU App Collection](https://github.com/accel-sim/gpu-app-collection) (GainSight used a lightly modified fork named Accel-Sim Benchmarks, which was hosted on `code.stanford.edu` and has not been migrated), where we have collected a set of common GPU applications and a common infrastructure for building
them with different versions of CUDA. If you use/extend this app framework, it makes Accel-Sim easily usable
with a few simple command lines. The instructions in this README will take you through how to use Accel-Sim with
the apps in from this collection as well as just on your own, with your own apps.

AccelWattch microbenchmarks and AccelWattch validation set benchmarks are also included. For more information on these benchmarks, please look at Kandiah et al.'s [MICRO 2021 paper](http://paragon.cs.northwestern.edu/papers/2021-MICRO-AccelWattch-Kandiah.pdf) and [AccelWattch MICRO'21 Artifact Manual](https://github.com/accel-sim/accel-sim-framework/blob/release/AccelWattch.md).

## Accel-Sim Components

![Accel-Sim Overview](https://accel-sim.github.io/assets/img/accel-sim-crop.svg)

1. **Accel-Sim Tracer**: An NVBit tool for generating SASS traces from CUDA applications. Code for the tool lives in ./util/tracer\_nvbit/. To make the tool:

    ```bash
    export CUDA_INSTALL_PATH=<your_cuda>
    export PATH=$CUDA_INSTALL_PATH/bin:$PATH
    export PROJECT_ROOT=<path_to_gainsight_checkout>
    ./util/tracer_nvbit/install_nvbit.sh
    make -C ./util/tracer_nvbit/
    ```

    In GainSight, NVBit comes from the `lib/nvbit_release` submodule ([peijli/NVBit](https://github.com/peijli/NVBit), branch `gainsight`).
    NVIDIA's proprietary NVBit core is not stored in git, so `install_nvbit.sh` runs `lib/nvbit_release/fetch_nvbit_core.sh` to download it from the official NVBit 1.7.4 release, then links it into `util/tracer_nvbit/nvbit_release`.
    ---
    *A simple example*

    The following example demonstrates how to trace the simple rodinia functional tests
    that get run in the upstream Accel-Sim repository's Travis CI.

    ```bash
    # Make sure CUDA_INSTALL_PATH is set, and PATH includes nvcc

    # Get the applications, their data files and build them:
    git clone https://github.com/accel-sim/gpu-app-collection.git accel-sim-benchmarks
    source ./accel-sim-benchmarks/src/setup_environment
    make -j -C ./accel-sim-benchmarks/src rodinia_2.0-ft
    make -C ./accel-sim-benchmarks/src data

    # Run the applications with the tracer (remember you need a real GPU for this):
    ./util/tracer_nvbit/run_hw_trace.py -B rodinia_2.0-ft -D <gpu-device-num-to-run-on>
    ```

    That's it. The traces for the short-running rodinia tests will be generated in:
    ```bash
    ./hw_run/traces/
    ```

    To extend the tracer, use other apps and understand what, exactly is going on, read [this](util/tracer_nvbit/README.md).

    ---
    For convience, we have included a repository of pre-traced applications - to get all those traces, simply run:
    ```bash
    ./get-accel-sim-traces.py
    ```
    and follow the instructions.

2. **Accel-Sim SASS Frontend and Simulation Engine**: A simulator frontend that consumes SASS traces and feeds them into a performance model. The intial release of Accel-Sim coincides with the release of [GPGPU-Sim 4.2.1](gpu-simulator/gpgpu-sim4.md), which acts as the detailed performance model. To build the Accel-Sim simulator that uses the traces, do the following:
    ```bash
    pip3 install -r requirements.txt
    source ./gpu-simulator/setup_environment.sh
    make -j -C ./gpu-simulator/
    ```

    > [!note]
    > **Inside GainSight**, skip `pip3 install -r requirements.txt`: these packages are part of the uv environment in [GainSight's `pyproject.toml`](https://github.com/peijli/gainsight/blob/master/pyproject.toml). Run `uv sync` in the GainSight repository root instead (see the [installation guide](https://github.com/peijli/gainsight/wiki/Installation#7-install-python-dependencies)). `requirements.txt` remains for using this fork on its own.
    This will produce an executable in:
    ```bash
    ./gpu-simulator/bin/release/accel-sim.out
    ```

    *Running the simple example from bullet 1*
    ```bash
    ./util/job_launching/run_simulations.py -B rodinia_2.0-ft -C QV100-SASS -T ./hw_run/traces/device-<device-num>/<cuda-version>/ -N myTest
    ```
    The above command will run the workloads in Accel-Sim's SASS traces-driven mode. You can also run the workloads in PTX mode using:
    ```txt
    PTX mode usage: ./util/job_launching/run_simulations.py -B <benchmark> -C <gpu_config> -N <run_identifier>
    Optional:
    [-B benchmark]              (From the gpu-app-collection compiled in Step 1)
    [-C gpu_config]             (List of supported configs: accel-sim-framework/util/job_launching/configs/define-standard-cfgs.yml)
    ```
    Eg:
    ```bash
    ./util/job_launching/run_simulations.py -B rodinia_2.0-ft -C QV100-PTX -N myTest-PTX
    ```


    You can monitor the tests using:
    ```bash
    ./util/job_launching/monitor_func_test.py -v -N myTest
    ```
    After the jobs finish - you can collect all the stats using:
    ```bash
    ./util/job_launching/get_stats.py -N myTest | tee stats.csv
    ```

    If you want to run the accel-sim.out executable command itself for specific workload, you can use:
    ```bash
    /gpu-simulator/bin/release/accel-sim.out -trace ./hw_run/rodinia_2.0-ft/9.1/backprop-rodinia-2.0-ft/4096___data_result_4096_txt/traces/kernelslist.g -config ./gpu-simulator/gpgpu-sim/configs/tested-cfgs/SM7_QV100/gpgpusim.config -config ./gpu-simulator/configs/tested-cfgs/SM7_QV100/trace.config
    ```
    <!-- However, we encourage you to use our workload launch manager 'run_simulations' script as shown above, which will greatly simplify the simulation process and increase productivity. -->
    However, we encourage you to utilize the scripts in <https://github.com/peijli/gainsight/tree/master/scripts> and <https://github.com/peijli/gainsight/tree/master/backend/python-scripts> to run the simulator and collect the stats, which will greatly simplify the simulation process and increase productivity.

    To understand what is going on and how to just run the simulator in isolation without the framework, read [this](https://github.com/accel-sim/accel-sim-framework/tree/dev/util/job_launching/README.md).

    To better undersatnd the Accel-Sim front-end and the interface with GPGPU-Sim, read [this](https://github.com/accel-sim/accel-sim-framework/blob/dev/gpu-simulator/README.md).

<!-- 3. **Accel-Sim Correlator**: A tool that matches, plots and correlates statistics from the performance model with real hardware statistics generated by profiling tools. To use the correlator, you must first generate hardware output and simulation statistics. To generate output from the GPU, use the scripts in [./util/hw_stats](./util/hw_stats).
For example, to generate the profiler numbers for the short-running apps in our running example, do the following:
Note that this step assumes you have already built the apps using the instructions from (1).
```bash
./util/hw_stats/run_hw.py -B rodinia_2.0-ft
```

Note: Different cards support different profilers. By default - this script will use nvprof. However, you can use nsight-cli instead using:
```bash
./util/hw_stats/run_hw.py -B rodinia_2.0-ft --nsight_profiler --disable_nvprof
```

All the stats will be output in:
```bash
./hw_run/...
```

Note - that in order to correlate our running example with your local machine - you need to have a QV100 card.
However - we also provide a comprehensive suite of hardware profiling results, which can be obtained by running:
```bash
./util/hw_stats/get_hw_data.sh
```

Now you can use the statistics from the simulation run you did in (2) to correlate with these results.
To generate stats that can be correlated - do the following:
```bash
./util/job_launching/get_stats.py -R -k -K -B rodinia_2.0-ft -C QV100-SASS | tee per.kernel.stats.csv
```

To run the correlator - do the following:
```
./util/plotting/plot-correlation.py -c per.kernel.stats.csv -H ./hw_run/QUADRO-V100/device-0/9.1/
```

The script may take a few minutes to run (primarily because it is parsing a large amount of hardware data for >150 apps).
Stdout will print the summary of counters error, correlation, etc. and a set of correlation plots will be generated
in:
```
./util/plotting/correl-html/
```

Here you will find interactive HTML plots, csvs and textual summaries of how well the simulator correlated against hardware on both a per-kernel and per-app basis.
Note that the simple tests we ran in this tutorial are short running and not generally representative of scaled GPU apps and are just meant to quickly validate you can get Accel-Sim working.
For a true validation, you should attempt correlating the fully-scaled set of apps used in the paper.
**These will take hours to run (even on a cluster), and some consume significant memory**, but can be run using:

```bash
./util/job_launching/run_simulations.py -B rodinia-3.1,GPU_Microbenchmark,sdk-4.2-scaled,parboil,polybench,cutlass_5_trace,Deepbench_nvidia -C QV100-SASS -T ~/../common/accel-sim/traces/tesla-v100/latest/ -N all-apps -M 70G

# Once complete, collect the stats and plot
./util/job_launching/get_stats.py -k -K -R -N all-apps | tee all-apps.csv
./util/plotting/plot-correlation.py -c all-apps.csv -H ./hw_run/QUADRO-V100/device-0/9.1/
```


4. **Accel-Sim Tuner**: An automated tuner that automates configuration file generation from a detailed microbenchmark suite. You need to provide a C header file `hw_def` that contains minimal information about the hardware model. This file is used to configure and tune the microbenchmarks for the unduerline hardware. See an example of Ampere RTX 3060 card [here](https://github.com/accel-sim/accel-sim-framework/blob/dev/util/tuner/GPU_Microbenchmark/hw_def/ampere_RTX3070_hw_def.h). Then, compile and run the microbenchmarks and the tuner:

  ```bash
  # Make sure PATH includes nvcc
  # If your hardware has new compute capability, ensure to add it in the /GPU_Microbenchmark/common/common.mk
  # Compile microbenchmarks
  make -C ./util/tuner/GPU_Microbenchmark/
  # Set the device id that you want to tune to
  # If you do not know the device id, run ./tuner/GPU_Microbenchmark/bin/list_devices
  export CUDA_VISIBLE_DEVICES=0
  # Run the ubench and save output in stats.txt
  ./util/tuner/GPU_Microbenchmark/run_all.sh | tee stats.txt
  # Run the tuner with the stats.txt from the previous step
  ./util/tuner/tuner.py -s stats.txt
  ```

  The tuner.py script will parse the microbenchmarks output and generate a folder with the same device name (e.g. "RTX_3060"). The folder will contain the config files for GPGPU-Sim performance model and Accel-Sim trace-driven front-end that matche and model the underline hardware as much as possible. For more detilas about the Accel-Sim tuner and the microbemcakring suite, read [this](https://github.com/accel-sim/accel-sim-framework/tree/dev/util/tuner#readme).
 -->
