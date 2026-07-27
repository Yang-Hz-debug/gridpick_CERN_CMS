#!/bin/bash
#====================================================================
# run_all.sh
# Main driver script for:
#   1) Extract tarballs for HB & HW samples + SM
#   2) Generate 250k LHE events using each gridpack
#   3) Convert LHE → ROOT
#   4) Draw plots & output Higgs pT bin ratios
#
# All changes are confined to THIS directory:
#   Draw_new_20260706_for_reweight/
#====================================================================

set -e

# ---------- Configuration ----------
WORK_DIR="$(cd "$(dirname "$0")" && pwd)"
echo "Working directory: ${WORK_DIR}"
cd "${WORK_DIR}"

# Path to tarball source (DO NOT modify anything there!)
TARBALL_SOURCE_DIR="/eos/user/h/haozhong/genNANOAOD_SMEFT_gridpick/genproductions/bin/MadGraph5_aMCatNLO"

# Gridpack parameters
NEVT=250000          # 250k events per sample
RSEED=12345          # random seed
NCPU=8               # number of CPUs (adjust as needed)

# ---------- Define samples ----------
# # HB samples
# HB_SAMPLES=(
#     # "HB0p9"
#     # "HB0p45"
#     # "HB0p18"
#     # "HB1p35"
# )
# HB samples (36个)
HB_SAMPLES=(
    "HB0p01"
    "HB0p0848"  #no lhe 
    "HB0p1595"  #no lhe 
#    # "HB0p18"
    "HB0p2343"
#     "HB0p309"
#     "HB0p3838"
#     "HB0p4585"
#   # "HB0p45"
#     "HB0p5333"
#     "HB0p608"
#     "HB0p6828"
#     "HB0p7575"
#     "HB0p8323"
#     "HB0p907"
#     "HB0p9818"
#   # "HB0p9"
#     "HB1p0565" #上次中断
#     "HB1p1313"
#     "HB1p206"
#     "HB1p2808"
#     "HB1p3555"
#   # "HB1p35"
#     "HB1p4303"
#     "HB1p505"
#     "HB1p5798"
#     #############
    "HB1p6545"
    "HB1p7293"
    "HB1p804"
    "HB1p8787"
    "HB1p9535"
    "HB2p0282"
    "HB2p103"
    "HB2p1778"
    "HB2p2525"
    "HB2p3273"
)


# # HW samples
# HW_SAMPLES=(
#     # "HW0p4"
#     # "HW0p16"
# )

# HW samples (34个)
HW_SAMPLES=(
    "HW0p005"
    "HW0p0424"
    "HW0p0798"
    "HW0p1171"
    "HW0p1545"
   # "HW0p16"
    "HW0p1919"
    "HW0p2293"
    "HW0p2666"
    "HW0p304"
    "HW0p3414"
    "HW0p3788"
    "HW0p4161"
    "HW0p4535"
    "HW0p4909"
   # "HW0p4"
    "HW0p5282"
    "HW0p5656"
    "HW0p603"
    "HW0p6404"
    "HW0p6778"
    "HW0p7151"
    "HW0p7525"
    "HW0p7899"
    "HW0p8273"
    "HW0p8646"
    "HW0p902"
    "HW0p9394"
    "HW0p9768"
    "HW1p0141"
    "HW1p0515"
    "HW1p0889"
    "HW1p1262"
    "HW1p1636"
)

# SM (common to both)
SM_SAMPLE="SM"

# Combined list for tarball extraction & event generation
ALL_SAMPLES=()
for s in "${HB_SAMPLES[@]}"; do ALL_SAMPLES+=("${s}"); done
for s in "${HW_SAMPLES[@]}"; do ALL_SAMPLES+=("${s}"); done
ALL_SAMPLES+=("${SM_SAMPLE}")

# Naming prefix
PREFIX="ZH_Hto2B_Zto2L_SMEFTsim_topU3l"
TARBALL_SUFFIX="_el8_amd64_gcc10_CMSSW_12_4_8_tarball.tar.xz"

# ================================================================
# Step 1: Copy & extract tarballs for all samples
# ================================================================
echo ""
echo "========================================"
echo "STEP 1: Copy & extract tarballs"
echo "========================================"

for CORE_PARAM in "${ALL_SAMPLES[@]}"; do
    SAMPLE_NAME="${PREFIX}_${CORE_PARAM}"
    SAMPLE_DIR="${WORK_DIR}/${SAMPLE_NAME}"
    TARBALL_FILE="${PREFIX}_${CORE_PARAM}${TARBALL_SUFFIX}"
    TARBALL_PATH="${TARBALL_SOURCE_DIR}/${TARBALL_FILE}"
    
    echo ""
    echo "--- Processing: ${CORE_PARAM} ---"
    
    # Create sample directory
    mkdir -p "${SAMPLE_DIR}"
    
    # Check if tarball exists
    if [ ! -f "${TARBALL_PATH}" ]; then
        echo "ERROR: Tarball not found at ${TARBALL_PATH}"
        echo "Skipping ${CORE_PARAM}..."
        continue
    fi
    
    # Check if already extracted (process dir exists)
    if [ -d "${SAMPLE_DIR}/process" ] && [ -f "${SAMPLE_DIR}/runcmsgrid.sh" ]; then
        echo "  Tarball already extracted in ${SAMPLE_DIR}, skipping extraction."
    else
        echo "  Copying tarball to ${SAMPLE_DIR}/"
        cp "${TARBALL_PATH}" "${SAMPLE_DIR}/"
        
        echo "  Extracting tarball..."
        cd "${SAMPLE_DIR}"
        tar xaf "${TARBALL_FILE}" || { echo "  ERROR: extraction failed for ${CORE_PARAM}"; cd "${WORK_DIR}"; continue; }
        cd "${WORK_DIR}"
        echo "  Extraction complete."
    fi
done

# # ================================================================
# # Step 2: Run gridpack to generate 250k events
# # ================================================================
# echo ""
# echo "========================================"
# echo "STEP 2: Generate 250k events per sample"
# echo "========================================"

# for CORE_PARAM in "${ALL_SAMPLES[@]}"; do
#     SAMPLE_NAME="${PREFIX}_${CORE_PARAM}"
#     SAMPLE_DIR="${WORK_DIR}/${SAMPLE_NAME}"
    
#     echo ""
#     echo "--- Generating events for: ${CORE_PARAM} ---"
    
#     if [ ! -d "${SAMPLE_DIR}" ]; then
#         echo "  ERROR: Directory ${SAMPLE_DIR} does not exist. Skipping."
#         continue
#     fi
    
#     # Check if cmsgrid_final.lhe already exists and enough(skip generation)
#     if [ -f "${SAMPLE_DIR}/cmsgrid_final.lhe" ]; then
#         echo "  cmsgrid_final.lhe already exists. Checking event count..."
#         N_EVENTS=$(grep -c "<event>" "${SAMPLE_DIR}/cmsgrid_final.lhe" || true)
#         echo "  Found ${N_EVENTS} events in existing file."
#         if [ "${N_EVENTS}" -ge "${NEVT}" ]; then
#             echo "  Sufficient events already exist. Skipping generation."
#             continue
#         else
#             echo "  Only ${N_EVENTS} events, need ${NEVT}. Re-generating..."
#         fi
#     fi
#     # Check if ZH_analysis.root already exists and has sufficient events
#     if [ -f "${SAMPLE_DIR}/ZH_analysis.root" ]; then
#         echo "  ZH_analysis.root already exists. Checking event count..."
#         N_EVENTS=$(root -l -b -q "${SAMPLE_DIR}/ZH_analysis.root" -e 'events->GetEntries()' 2>&1 | grep -o '[0-9]*' | tail -1)
#         echo "  Found ${N_EVENTS} events in existing ROOT file."
#         if [ "${N_EVENTS}" -ge "${NEVT}" ]; then
#             echo "  Sufficient events already exist. Skipping generation."
#             continue
#         else
#             echo "  Only ${N_EVENTS} events, need ${NEVT}. Re-generating..."
#         fi
#     else
#         echo "  WARNING: ZH_analysis.root was not created for ${CORE_PARAM}."
#     fi
#     # Check if runcmsgrid.sh exists
#     if [ ! -f "${SAMPLE_DIR}/runcmsgrid.sh" ]; then
#         echo "  ERROR: runcmsgrid.sh not found in ${SAMPLE_DIR}. Skipping."
#         continue
#     fi
    
#     echo "  Running: ./runcmsgrid.sh ${NEVT} ${RSEED} ${NCPU}"
#     cd "${SAMPLE_DIR}"
#     # Run the gridpack
#     ./runcmsgrid.sh "${NEVT}" "${RSEED}" "${NCPU}" 2>&1 | tee "gridrun_${CORE_PARAM}.log"
#     RUN_STATUS=$?
#     cd "${WORK_DIR}"
    
#     if [ ${RUN_STATUS} -ne 0 ]; then
#         echo "  WARNING: runcmsgrid.sh returned exit code ${RUN_STATUS} for ${CORE_PARAM}"
#         echo "  Continuing anyway..."
#     else
#         echo "  Event generation complete for ${CORE_PARAM}."
#     fi
    
#     # Verify output
#     if [ -f "${SAMPLE_DIR}/cmsgrid_final.lhe" ]; then
#         N_EVENTS=$(grep -c "<event>" "${SAMPLE_DIR}/cmsgrid_final.lhe" || true)
#         echo "  Generated ${N_EVENTS} events for ${CORE_PARAM}."
#     else
#         echo "  WARNING: cmsgrid_final.lhe not found for ${CORE_PARAM}. Check the log."
#     fi
# done

# # ================================================================
# # Step 3: Convert LHE → ROOT
# # ================================================================
# echo ""
# echo "========================================"
# echo "STEP 3: Convert LHE → ROOT"
# echo "========================================"

# for CORE_PARAM in "${ALL_SAMPLES[@]}"; do
#     SAMPLE_NAME="${PREFIX}_${CORE_PARAM}"
#     SAMPLE_DIR="${WORK_DIR}/${SAMPLE_NAME}"
    
#     echo ""
#     echo "--- Converting LHE → ROOT for: ${CORE_PARAM} ---"
    
#     if [ ! -d "${SAMPLE_DIR}" ]; then
#         echo "  ERROR: Directory ${SAMPLE_DIR} does not exist. Skipping."
#         continue
#     fi
    
#     # Check if LHE file exists
#     LHE_FILE=""
#     if [ -f "${SAMPLE_DIR}/cmsgrid_final.lhe" ]; then
#         LHE_FILE="${SAMPLE_DIR}/cmsgrid_final.lhe"
#     elif [ -f "${SAMPLE_DIR}/cmsgrid_final.lhe.gz" ]; then
#         echo "  Found compressed LHE file, decompressing..."
#         gunzip -f "${SAMPLE_DIR}/cmsgrid_final.lhe.gz"
#         LHE_FILE="${SAMPLE_DIR}/cmsgrid_final.lhe"
#     fi
#     # Check if cmsgrid_final.lhe already exists and enough(skip generation)
#     if [ -f "${SAMPLE_DIR}/cmsgrid_final.lhe" ]; then
#         echo "  cmsgrid_final.lhe already exists. Checking event count..."
#         N_EVENTS=$(grep -c "<event>" "${SAMPLE_DIR}/cmsgrid_final.lhe" || true)
#         echo "  Found ${N_EVENTS} events in existing file."
#         if [ "${N_EVENTS}" -ge "${NEVT}" ]; then
#             echo " Enough lhe event to convers"
#         else
#             echo "  Only ${N_EVENTS} events, need ${NEVT}. Please Re-generating..."
#             continue 
#         fi
#     fi
#     # Check if ROOT file already exists and has sufficient events
#     if [ -f "${SAMPLE_DIR}/ZH_analysis.root" ]; then
#         echo "  ZH_analysis.root already exists. Checking event count..."
#         N_EVENTS=$(root -l -b -q "${SAMPLE_DIR}/ZH_analysis.root" -e 'events->GetEntries()' 2>&1 | grep -o '[0-9]*' | tail -1)
#         echo "  Conversion complete for ${CORE_PARAM}. ROOT file has ${N_EVENTS} events."
#         if [ "${N_EVENTS}" -ge "${NEVT}" ]; then
#             echo "  Sufficient events already exist. Skipping conversion."
#             continue
#         else
#             echo "  Only ${N_EVENTS} events, need ${NEVT}. Re-converting..."
#         fi
#     else
#         echo "  WARNING: ZH_analysis.root was not created for ${CORE_PARAM}."
#     fi

#     if [ -z "${LHE_FILE}" ]; then
#         echo "  WARNING: No LHE file found for ${CORE_PARAM}. Skipping."
#         continue
#     fi
    
#     # Check if ROOT file already exists
#     if [ -f "${SAMPLE_DIR}/ZH_analysis.root" ]; then
#         echo "  ZH_analysis.root already exists. Skipping conversion."
#         continue
#     fi
    
#     cd "${SAMPLE_DIR}"
#     echo "  Running LHE → ROOT conversion in ${SAMPLE_DIR}"
    
#     # Run the ROOT macro (reads cmsgrid_final.lhe from current dir) - DISABLED (memory issue with 250k events)
#     # root -l -b -q "${WORK_DIR}/lhetoroot_250k.C" 2>&1 | tee "lhe2root_${CORE_PARAM}.log"
    
#     # Use Python test script instead 
#     # python3 "${WORK_DIR}/lhetoroot_test.py" 2>&1 | tee "lhe2root_${CORE_PARAM}.log"
    
#     cd "${WORK_DIR}"
    
#     if [ -f "${SAMPLE_DIR}/ZH_analysis.root" ]; then
#         echo "  Conversion complete for ${CORE_PARAM}."
#     else
#         echo "  WARNING: ZH_analysis.root was not created for ${CORE_PARAM}."
#     fi
# done

# # ================================================================
# # Step 4: Draw plots for HB and HW
# # ================================================================
# echo ""
# echo "========================================"
# echo "STEP 4: Draw plots & output ratios"
# echo "========================================"

# echo ""
# echo "--- Drawing HB plots ---"
# # root -l -b -q 'draw_hb_hw_250k.C("HB")' 2>&1 | tee draw_HB.log   # DISABLED (memory issue)
# python3 "${WORK_DIR}/draw_hb_hw_test.py" "HB" 2>&1 | tee draw_HB_test.log

# echo ""
# echo "--- Drawing HW plots ---"
# # root -l -b -q 'draw_hb_hw_250k.C("HW")' 2>&1 | tee draw_HW.log   # DISABLED (memory issue)
# python3 "${WORK_DIR}/draw_hb_hw_test.py" "HW" 2>&1 | tee draw_HW_test.log

# # ================================================================
# # Step 5: Collect results
# # ================================================================
# echo ""
# echo "========================================"
# echo "STEP 5: Results summary"
# echo "========================================"

# echo ""
# echo "Generated PNG plots in: ${WORK_DIR}"
# ls -lh "${WORK_DIR}"/*.png 2>/dev/null || echo "  (No PNG files found)"

# echo ""
# echo "Ratio output files in: ${WORK_DIR}"
# ls -lh "${WORK_DIR}"/ratio_hpt_*.txt 2>/dev/null || echo "  (No ratio files found)"

# echo ""
# echo "========================================"
# echo "  ALL DONE!"
# echo "========================================"
# echo ""
# echo "Check the following results:"
# echo "  - Plots:   ${WORK_DIR}/*.png"
# echo "  - HB ratio: ${WORK_DIR}/ratio_hpt_HB_norm.txt (lumi-norm)"
# echo "  - HB ratio: ${WORK_DIR}/ratio_hpt_HB_nonorm.txt (event-norm)"
# echo "  - HW ratio: ${WORK_DIR}/ratio_hpt_HW_norm.txt (lumi-norm)"
# echo "  - HW ratio: ${WORK_DIR}/ratio_hpt_HW_nonorm.txt (event-norm)"
# echo ""
# echo "To run manually again:"
# echo "  cd ${WORK_DIR}"
# echo "  source /cvmfs/sft.cern.ch/lcg/app/releases/ROOT/... (setup root)"
# echo "  ./run_all.sh"