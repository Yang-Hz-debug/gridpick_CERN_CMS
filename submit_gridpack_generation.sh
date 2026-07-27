#!/bin/bash

memory=${1}
diskspace=${2}
masterqueue=${3}
name=${4}
carddir=${5}
rundir=${6}
workqueue=${7}
scram_arch=${8}
cmssw_version=${9}

bsub -q ${masterqueue} -C 0  -R "rusage[mem=${memory}:pool=${diskspace}]" "export PRODHOME=`pwd`; gridpack_generation.sh ${name} ${carddir}  ${workqueue} ${scram_arch} ${cmssw_version}"
