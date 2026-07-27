#!/bin/bash

memory=${1}
masterqueue=${2}
name=${3}
carddir=${4}
rundir=${5}
workqueue=${6}
scram_arch=${7}
cmssw_version=${8}

bsub -q ${masterqueue} -C 0  -R "rusage[mem=${memory}]" "cd `pwd`; gridpack_generation.sh ${name} ${carddir} ${rundir} ${workqueue} ${scram_arch} ${cmssw_version}"
