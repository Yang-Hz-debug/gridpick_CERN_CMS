#!/bin/bash
#====================================================================
# test_local.sh
# Run a small test locally to verify the full chain works.
# 
# This script:
#   1) Extracts tarballs (if not already done)
#   2) Generates SMALL number of events (default: 1000)
#   3) Converts LHE → ROOT
#   4) Runs the drawing macro
#
# Usage: ./test_local.sh [nevents] [ncpu]
#   nevents : events per sample (default: 1000)
#   ncpu    : CPUs (default: 2)
#====================================================================

set -e

WORK_DIR="$(cd "$(dirname "$0")" && pwd)"
cd "${WORK_DIR}"

NEVENTS=${1:-2}
NCPU=${2:-3}
RSEED=42

TARBALL_SOURCE_DIR="/eos/user/h/haozhong/genNANOAOD_SMEFT_gridpick/old_genproductions_scripts/bin/MadGraph5_aMCatNLO"
PREFIX="ZH_Hto2B_Zto2L_SMEFTsim_topU3l"
TARBALL_SUFFIX="_el8_amd64_gcc10_CMSSW_12_4_8_tarball.tar.xz"

# Test only ONE sample (SM) for quick verification
TEST_SAMPLES=("SM" "HB0p9" "HW0p4")

echo "========================================"
echo " LOCAL TEST: ${NEVENTS} events per sample"
echo "========================================"

# # ----- Step 1: Extract tarball -----
# echo ""
# echo "--- Step 1: Extract tarball ---"

# for CORE_PARAM in "${TEST_SAMPLES[@]}"; do
#     SAMPLE_NAME="${PREFIX}_${CORE_PARAM}"
#     SAMPLE_DIR="${WORK_DIR}/${SAMPLE_NAME}"
#     TARBALL_FILE="${PREFIX}_${CORE_PARAM}${TARBALL_SUFFIX}"
    
#     mkdir -p "${SAMPLE_DIR}"
    
#     if [ -d "${SAMPLE_DIR}/process" ] && [ -f "${SAMPLE_DIR}/runcmsgrid.sh" ]; then
#         echo "  Already extracted: ${SAMPLE_NAME}"
#     else
#         echo "  Copying & extracting ${TARBALL_FILE}..."
#         cp "${TARBALL_SOURCE_DIR}/${TARBALL_FILE}" "${SAMPLE_DIR}/"
#         cd "${SAMPLE_DIR}"
#         tar xaf "${TARBALL_FILE}"
#         cd "${WORK_DIR}"
#         echo "  Done."
#     fi
# done

# # ----- Step 2: Generate events -----
# echo ""
# echo "--- Step 2: Generate ${NEVENTS} events ---"

# for CORE_PARAM in "${TEST_SAMPLES[@]}"; do
#     SAMPLE_NAME="${PREFIX}_${CORE_PARAM}"
#     SAMPLE_DIR="${WORK_DIR}/${SAMPLE_NAME}"
    
#     echo "  Running: ./runcmsgrid.sh ${NEVENTS} ${RSEED} ${NCPU}"
#     cd "${SAMPLE_DIR}"
#     ./runcmsgrid.sh "${NEVENTS}" "${RSEED}" "${NCPU}" 2>&1 | tee "gridrun_test.log"
#     cd "${WORK_DIR}"
    
#     if [ -f "${SAMPLE_DIR}/cmsgrid_final.lhe" ]; then
#         N_EVENTS=$(grep -c "<event>" "${SAMPLE_DIR}/cmsgrid_final.lhe" || true)
#         echo "  Generated ${N_EVENTS} events."
#     fi
# done

# ----- Step 3: Convert LHE → ROOT -----
echo ""
echo "--- Step 3: Convert LHE → ROOT ---"

for CORE_PARAM in "${TEST_SAMPLES[@]}"; do
    SAMPLE_NAME="${PREFIX}_${CORE_PARAM}"
    SAMPLE_DIR="${WORK_DIR}/${SAMPLE_NAME}"
    
    echo "  Converting ${CORE_PARAM}..."
    cd "${SAMPLE_DIR}"
    # root -l -b -q "${WORK_DIR}/lhetoroot_250k.C" 2>&1 | tee "lhe2root_test.log"   # DISABLED (memory issue)
    python3 "${WORK_DIR}/lhetoroot_test.py" 2>&1 | tee "lhe2root_test.log"
    cd "${WORK_DIR}"
    
    if [ -f "${SAMPLE_DIR}/ZH_analysis.root" ]; then
        echo "  ROOT file created."
    fi
done

# ----- Step 4: Run drawing -----
echo ""
echo "--- Step 4: Run drawing (will only have SM, so will show errors for missing HB/HW - that's OK) ---"

echo "  Attempting drawing (will warn about missing HB/HW files, but tests the code path)..."
# root -l -b -q 'draw_hb_hw_250k.C("HB")' 2>&1 | tail -20   # DISABLED (memory issue)
python3 "${WORK_DIR}/draw_hb_hw_test.py" "HB" 2>&1 | tail -20
# python3 "${WORK_DIR}/draw_hb_hw_test.py" "HW" 2>&1 | tail -20

# ----- Summary -----
echo ""
echo "========================================"
echo " LOCAL TEST COMPLETE"
echo "========================================"
echo ""
echo "Check output files:"
ls -lh "${WORK_DIR}"/*.png 2>/dev/null || echo "  (no PNG - expected if only SM was processed)"
ls -lh "${WORK_DIR}"/ratio_hpt_*.txt 2>/dev/null || echo "  (no ratio files - expected if only SM was processed)"
echo ""
echo "NOTE: For a full test, edit TEST_SAMPLES in this script"
echo "to include \"HB0p9\" and \"HW0p4\" as well, e.g.:"
echo "  TEST_SAMPLES=(\"SM\" \"HB0p9\" \"HW0p4\")"
echo ""
echo "For full production:"
echo "  Step 1: ./submit_condor_jobs.sh    (submit to condor)"
echo "  Step 2: ./run_all.sh               (LHE→ROOT + draw)"