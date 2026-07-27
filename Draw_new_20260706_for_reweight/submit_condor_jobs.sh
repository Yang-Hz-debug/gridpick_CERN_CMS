#!/bin/bash

set -e

# ----- Configuration -----
WORK_DIR="$(cd "$(dirname "$0")" && pwd)"
cd "${WORK_DIR}"

# Job parameters
NEVENTS=${1:-600000}
RSEED=${2:-12345}
NCPU=${3:-4}

# Samples
PREFIX="ZH_Hto2B_Zto2L_SMEFTsim_topU3l"

CORE_PARAMS=(
    #"HB0p9"
    # "HB0p45"
    # "HB0p18"
    # "HB1p35"
    # "HW0p4"
    # "HW0p16"
    # "SM"
 ###重新跑
  "HB0p01" #NEEDS RE-RUN Nolhe no root############OK! # you lhe 正在重新跑not sure ,because not use eos condor env
  "HB0p0848" #OOK600k############OK!   ##重新解压吧 ?作业呢
  "HB0p1595" #OOK############OK!   ##重新解压吧 
  "HB0p18" #OOK
  "HB0p2343" #OOK############OK!   #在第二轮重跑
  "HB0p309" #OOK############OK!
  "HB0p3838" #OOK############OK!
  "HB0p4585" #OOK############OK!
   "HB0p45" #OOK
#    "HB0p5333" #############OK!
#    "HB0p608" #############OK!
#    "HB0p6828" #############OK! ##10 +2
#     "HB0p7575" #############OK! 
#     "HB0p8323" #############OK! 
#      "HB0p907" #############OK! 
#     "HB0p9818"#############OK! 
#   # "HB0p9"
#     "HB1p0565"#############OK!  #上次中断
#     "HB1p1313"#############OK!
#     "HB1p206" #############OK!
#     "HB1p2808"#############OK!
#     "HB1p3555"#############OK!
#   # "HB1p35"
#     "HB1p4303"#############OK! ##10 +2
#     "HB1p505" #############OK!
#     "HB1p5798"#############OK!
#######second
#     "HB1p6545" #############OK!
#     "HB1p7293" #############OK!
#     "HB1p804"  #############OK!
#     "HB1p8787" #############OK!
#     "HB1p9535" #############OK!
#     "HB2p0282" #############OK!
#     "HB2p103"  #############OK!
#     "HB2p1778" #############OK!
#     "HB2p2525" #############OK!
#     "HB2p3273" #############OK!


#     "HW0p005"  #############OK!
#     "HW0p0424" #############OK!
#     "HW0p0798" #############OK!
#     "HW0p1171" #############OK!
#     "HW0p1545" #############OK!
#    # "HW0p16"
#     "HW0p1919" #############OK!
#     "HW0p2293" #############OK!
#     "HW0p2666" #############OK!
#     "HW0p304"  #############OK!
#     "HW0p3414" #############OK!
#     "HW0p3788" #############OK!
# third
#     "HW0p4161" #############OK!
#     "HW0p4535" #############OK!
#     "HW0p4909" #############OK!
# #   # "HW0p4"
#     "HW0p5282" #############OK!
#     "HW0p5656" #############OK!
#     "HW0p603"  #############OK!
#     "HW0p6404" #############OK!
#     "HW0p6778" #############OK!
#     "HW0p7151" #############OK!
#     "HW0p7525" #############OK!
#     "HW0p7899" #############OK!
#     "HW0p8273" #############OK!
#     "HW0p8646" #############OK!
#     "HW0p902"  #############OK!
#     "HW0p9394" #############OK!
#     "HW0p9768" #############OK!
#     "HW1p0141" #############OK!
#     "HW1p0515" #############OK!
#     "HW1p0889" #############OK!
#     "HW1p1262" #############OK!
#     "HW1p1636" #############OK!
)

echo "========================================"
echo " Condor job submission for 250k events"
echo "========================================"
echo "Work dir: ${WORK_DIR}"
echo "Events:   ${NEVENTS}"
echo "Seed:     ${RSEED}"
echo "CPUs:     ${NCPU}"
echo "========================================"
echo ""

# ----- Function to check event count in LHE file -----
check_lhe_events() {
    local lhe_file=$1
    if [ -f "${lhe_file}" ]; then
        local n_events=$(grep -c "<event>" "${lhe_file}" 2>/dev/null || echo 0)
        echo "${n_events}"
    else
        echo "0"
    fi
}

# ----- Function to check event count in ROOT file -----
check_root_events() {
    local root_file=$1
    if [ -f "${root_file}" ]; then
        # Try to get event count from ROOT file
        local n_events=$(root -l -b -q "${root_file}" -e 'events->GetEntries()' 2>&1 | grep -o '[0-9]*' | tail -1 2>/dev/null || echo 0)
        # If root command fails or returns 0, try alternative method
        if [ -z "${n_events}" ] || [ "${n_events}" -eq 0 ]; then
            # Try using python to read ROOT file
            n_events=$(python3 -c "
import ROOT
try:
    f = ROOT.TFile.Open('${root_file}')
    if f and not f.IsZombie():
        tree = f.Get('events')
        if tree:
            print(tree.GetEntries())
        else:
            print(0)
        f.Close()
    else:
        print(0)
except:
    print(0)
" 2>/dev/null || echo 0)
        fi
        echo "${n_events}"
    else
        echo "0"
    fi
}

# ----- Check each sample and submit -----
SUBMITTED_COUNT=0
SKIPPED_COUNT=0

for CORE_PARAM in "${CORE_PARAMS[@]}"; do
    SAMPLE_NAME="${PREFIX}_${CORE_PARAM}"
    SAMPLE_DIR="${WORK_DIR}/${SAMPLE_NAME}"
    
    echo ""
    echo "========================================"
    echo "--- Processing: ${CORE_PARAM} ---"
    echo "========================================"
    
    if [ ! -d "${SAMPLE_DIR}" ]; then
        echo "ERROR: Directory ${SAMPLE_DIR} does not exist."
        echo "  Please extract tarball first! (run ./prepare_tarballs.sh or step 1 of run_all.sh)"
        SKIPPED_COUNT=$((SKIPPED_COUNT + 1))
        continue
    fi
    
    if [ ! -f "${SAMPLE_DIR}/runcmsgrid.sh" ]; then
        echo "ERROR: runcmsgrid.sh not found in ${SAMPLE_DIR}."
        echo "  Tarball may not be extracted properly."
        SKIPPED_COUNT=$((SKIPPED_COUNT + 1))
        continue
    fi
    
    # # ----- Check existing LHE file ----- #暂时不需要，只需要root够就行，lhe太大我删了几个
    LHE_FILE="${SAMPLE_DIR}/cmsgrid_final.lhe"
    LHE_EVENTS=$(check_lhe_events "${LHE_FILE}")
    
    # if [ "${LHE_EVENTS}" -ge "${NEVENTS}" ]; then
    #     echo "✓ LHE file has ${LHE_EVENTS} events (needs ${NEVENTS})."
    #     echo "  Sufficient events already exist. Skipping submission."
    #     SKIPPED_COUNT=$((SKIPPED_COUNT + 1))
    #     continue
    # fi
    
    # ----- Check existing ROOT file (may have been converted from LHE) -----
    ROOT_FILE="${SAMPLE_DIR}/ZH_analysis.root"
    if [ -f "${ROOT_FILE}" ]; then
        ROOT_EVENTS=$(check_root_events "${ROOT_FILE}")
        if [ "${ROOT_EVENTS}" -ge "${NEVENTS}" ]; then
            echo "✓ ROOT file has ${ROOT_EVENTS} events (needs ${NEVENTS})."
            echo "  Sufficient events already exist. Skipping submission."
            SKIPPED_COUNT=$((SKIPPED_COUNT + 1))
            continue
        else
            echo "  ROOT file exists but has only ${ROOT_EVENTS} events (needs ${NEVENTS})."
            # Check if LHE exists but with fewer events
            if [ "${LHE_EVENTS}" -ge 250000 ]; then
                echo "  LHE file has ${LHE_EVENTS} events. Needn't re-generate to get ${NEVENTS}."
                continue
            else
                echo "  LHE file has ${LHE_EVENTS} events. Will re-generate to get ${NEVENTS}."
            fi
        fi
    fi
    
    # ----- Need to generate events -----
    if [ "${LHE_EVENTS}" -gt 0 ]; then
        echo "  Existing LHE has ${LHE_EVENTS} events, need ${NEVENTS}."
        echo "  Will submit job to generate more events."
    else
        echo "  No LHE file found or it has 0 events."
        echo "  Will submit job to generate ${NEVENTS} events."
    fi
    
    # ----- Submit Condor job -----
    cd "${SAMPLE_DIR}"
    
    # Create condor submission file
    cat > submit.jds <<EOF
Universe = vanilla
Executable = runcmsgrid.sh
MY.WantOS   = "el8"
should_transfer_files = YES
when_to_transfer_output = ON_EXIT
transfer_output_files = ""
Arguments = ${NEVENTS} ${RSEED} ${NCPU}

output_destination = root://eosuser.cern.ch/${SAMPLE_DIR}
Output = job_${CORE_PARAM}.out
Error = job_${CORE_PARAM}.err
Log = job_${CORE_PARAM}.log

RequestMemory = 16GB
request_cpus  = ${NCPU}
request_disk  = 10000MB
+MaxRuntime   = 1864000
priority      = 10
requirements  = (OpSys == "LINUX") && (Arch == "X86_64")
+JobFlavour   = "testmatch"
Queue
EOF
    
    echo "  Submitting condor job for ${CORE_PARAM}..."
    module load lxbatch/eossubmit 2>/dev/null || true
    condor_submit submit.jds 2>&1 | tee -a "${WORK_DIR}/condor_submit.log"
    
    SUBMITTED_COUNT=$((SUBMITTED_COUNT + 1))
    cd "${WORK_DIR}"
    sleep 0.5  # small delay between submissions
done

echo ""
echo "========================================"
echo " Submission Summary:"
echo "  - Submitted: ${SUBMITTED_COUNT} jobs"
echo "  - Skipped:   ${SKIPPED_COUNT} samples (already have sufficient events)"
echo "========================================"
echo ""
echo " Use 'condor_q' to monitor status."
echo " After all jobs complete, run:"
echo "   ./run_all.sh"
echo " (it will skip Step 1 & 2 if LHE/ROOT files exist)"
echo "========================================"