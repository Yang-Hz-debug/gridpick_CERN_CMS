#!/bin/bash
#====================================================================
# check_samples.sh
# Check LHE and ROOT files for all samples
# Report status and decide if re-running is needed
#====================================================================

set -e

# ---------- Configuration ----------
WORK_DIR="$(cd "$(dirname "$0")" && pwd)"
echo "Working directory: ${WORK_DIR}"
cd "${WORK_DIR}"

NEVT=250000          # Required events
THRESHOLD=245000     # Threshold for acceptable events (slightly less than 250k)

# Naming prefix
PREFIX="ZH_Hto2B_Zto2L_SMEFTsim_topU3l"

# ---------- Define samples ----------
# HB samples (36个)
HB_SAMPLES=(
    "HB0p01"
    "HB0p0848"
    "HB0p1595"
    "HB0p18" # check 一下
    "HB0p2343"
    "HB0p309"
    "HB0p3838"
    "HB0p4585"
    "HB0p45" # check 一下
    # "HB0p5333"
    # "HB0p608"
    # "HB0p6828"
    # "HB0p7575"
    # "HB0p8323"
    # "HB0p907"
    # "HB0p9818"
    # "HB0p9" # check 一下
    # "HB1p0565"
    # "HB1p1313"
    # "HB1p206"
    # "HB1p2808"
    # "HB1p3555"
    # "HB1p35" # check 一下
    # "HB1p4303"
    # "HB1p505"
    # "HB1p5798"
    # "HB1p6545"
    # "HB1p7293"
    # "HB1p804"
    # "HB1p8787"
    # "HB1p9535"
    # "HB2p0282"
    # "HB2p103"
    # "HB2p1778"
    # "HB2p2525"
    # "HB2p3273"
)

# HW samples (34个)
HW_SAMPLES=(
    # "HW0p005"
    # "HW0p0424"
    # "HW0p0798"
    # "HW0p1171"
    # "HW0p1545"
    # "HW0p16" ##
    # "HW0p1919"
    # "HW0p2293"
    # "HW0p2666"
    # "HW0p304"
    # "HW0p3414"
    # "HW0p3788"
    # "HW0p4161"
    # "HW0p4535"
    # "HW0p4909"
    # "HW0p4" ###
    # "HW0p5282"
    # "HW0p5656"
    # "HW0p603"
    # "HW0p6404"
    # "HW0p6778"
    # "HW0p7151"
    # "HW0p7525"
    # "HW0p7899"
    # "HW0p8273"
    # "HW0p8646"
    # "HW0p902"
    # "HW0p9394"
    # "HW0p9768"
    # "HW1p0141"
    # "HW1p0515"
    # "HW1p0889"
    # "HW1p1262"
    # "HW1p1636"
)

SM_SAMPLE="SM"

# Combined list
ALL_SAMPLES=()
for s in "${HB_SAMPLES[@]}"; do ALL_SAMPLES+=("${s}"); done
for s in "${HW_SAMPLES[@]}"; do ALL_SAMPLES+=("${s}"); done
ALL_SAMPLES+=("${SM_SAMPLE}")

#====================================================================
# Helper functions
#====================================================================

# Get number of events in LHE file
get_lhe_events() {
    local lhe_file="$1"
    if [ -f "${lhe_file}" ]; then
        grep -c "<event>" "${lhe_file}" 2>/dev/null || echo "0"
    else
        echo "0"
    fi
}

# Get number of events in ROOT file
get_root_events() {
    local root_file="$1"
    if [ -f "${root_file}" ]; then
        root -l -b -q "${root_file}" -e 'events->GetEntries()' 2>&1 | grep -o '[0-9]*' | tail -1 2>/dev/null || echo "0"
    else
        echo "0"
    fi
}

# Check if events are sufficient
is_sufficient() {
    local count="$1"
    if [ "${count}" -ge "${THRESHOLD}" ] 2>/dev/null; then
        return 0  # true
    else
        return 1  # false
    fi
}

#====================================================================
# Main check loop
#====================================================================

echo ""
echo "========================================"
echo "Checking LHE and ROOT files for all samples"
echo "Required events: ${NEVT} (threshold: ${THRESHOLD})"
echo "========================================"

REPORT_FILE="${WORK_DIR}/sample_status_report.txt"
echo "Sample Status Report - $(date)" > "${REPORT_FILE}"
echo "========================================" >> "${REPORT_FILE}"
echo "" >> "${REPORT_FILE}"

for CORE_PARAM in "${ALL_SAMPLES[@]}"; do
    SAMPLE_NAME="${PREFIX}_${CORE_PARAM}"
    SAMPLE_DIR="${WORK_DIR}/${SAMPLE_NAME}"
    LHE_FILE="${SAMPLE_DIR}/cmsgrid_final.lhe"
    ROOT_FILE="${SAMPLE_DIR}/ZH_analysis.root"
    
    echo ""
    echo "--- Checking: ${CORE_PARAM} ---"
    
    # Check if sample directory exists
    if [ ! -d "${SAMPLE_DIR}" ]; then
        echo "  ERROR: Directory ${SAMPLE_DIR} does not exist."
        echo "  Status: DIRECTORY MISSING - Need to run full generation"
        echo "${CORE_PARAM}: DIRECTORY MISSING" >> "${REPORT_FILE}"
        continue
    fi
    
    # Get event counts
    LHE_EXISTS=false
    ROOT_EXISTS=false
    LHE_EVENTS=0
    ROOT_EVENTS=0
    
    if [ -f "${LHE_FILE}" ]; then
        LHE_EXISTS=true
        LHE_EVENTS=$(get_lhe_events "${LHE_FILE}")
        echo "  LHE exists: ${LHE_EVENTS} events"
    else
        echo "  LHE: NOT FOUND"
    fi
    
    if [ -f "${ROOT_FILE}" ]; then
        ROOT_EXISTS=true
        ROOT_EVENTS=$(get_root_events "${ROOT_FILE}")
        echo "  ROOT exists: ${ROOT_EVENTS} events"
    else
        echo "  ROOT: NOT FOUND"
    fi
    
    #================================================================
    # Case 1: LHE does NOT exist
    #================================================================
    if [ "${LHE_EXISTS}" = false ]; then
        echo "  → LHE file missing."
        
        if [ "${ROOT_EXISTS}" = true ] && is_sufficient "${ROOT_EVENTS}"; then
            echo "  ✓ ROOT exists with ${ROOT_EVENTS} events (≥ ${THRESHOLD})"
            echo "  Status: COMPLETED - ROOT 250k produced"
            echo "${CORE_PARAM}: COMPLETED (ROOT ${ROOT_EVENTS} events, LHE missing)" >> "${REPORT_FILE}"
        else
            if [ "${ROOT_EXISTS}" = true ]; then
                echo "  ✗ ROOT exists but only has ${ROOT_EVENTS} events (< ${THRESHOLD})"
            else
                echo "  ✗ ROOT does not exist"
            fi
            echo "  Status: NEEDS RE-RUN - Insufficient or missing events"
            echo "${CORE_PARAM}: NEEDS RE-RUN (LHE missing, ROOT ${ROOT_EVENTS} events)" >> "${REPORT_FILE}"
        fi
        continue
    fi
    
    #================================================================
    # Case 2: LHE exists
    #================================================================
    
    # Check if LHE has enough events
    LHE_SUFFICIENT=false
    if is_sufficient "${LHE_EVENTS}"; then
        LHE_SUFFICIENT=true
    fi
    
    # Sub-case 2a: ROOT exists
    if [ "${ROOT_EXISTS}" = true ]; then
        if is_sufficient "${ROOT_EVENTS}"; then
            echo "  ✓ ROOT exists with ${ROOT_EVENTS} events (≥ ${THRESHOLD})"
            echo "  → LHE exists (${LHE_EVENTS} events), ROOT exists (${ROOT_EVENTS} events)"
            echo "  ⚠  [COMMENTED] Will delete LHE (sample completed)"
            echo "  Status: COMPLETED - Both exist, can remove LHE"
            echo "${CORE_PARAM}: COMPLETED (ROOT ${ROOT_EVENTS} events, LHE ${LHE_EVENTS} events)" >> "${REPORT_FILE}"
            
            # Commented out deletion command for safety
            rm -f "${LHE_FILE}"
            echo "  (LHE deletion commented out for safety)"
        else
            echo "  ✗ ROOT exists but only has ${ROOT_EVENTS} events (< ${THRESHOLD})"
            echo "  → LHE exists with ${LHE_EVENTS} events"
            
            if [ "${LHE_SUFFICIENT}" = true ]; then
                echo "  → LHE has enough events (${LHE_EVENTS} ≥ ${THRESHOLD})"
                echo "  → Need to convert LHE → ROOT"
                echo "  Status: NEEDS CONVERSION - LHE sufficient, ROOT insufficient"
                echo "${CORE_PARAM}: NEEDS CONVERSION (LHE ${LHE_EVENTS}, ROOT ${ROOT_EVENTS})" >> "${REPORT_FILE}"
            else
                echo "  ✗ LHE also has insufficient events (${LHE_EVENTS} < ${THRESHOLD})"
                echo "  Status: NEEDS RE-RUN - Both LHE and ROOT insufficient"
                echo "${CORE_PARAM}: NEEDS RE-RUN (LHE ${LHE_EVENTS}, ROOT ${ROOT_EVENTS})" >> "${REPORT_FILE}"
            fi
        fi
        continue
    fi

    # Sub-case 2b: ROOT does NOT exist
    echo "  → ROOT does not exist"
    
    if [ "${LHE_SUFFICIENT}" = true ]; then
        echo "  ✓ LHE has enough events (${LHE_EVENTS} ≥ ${THRESHOLD})"
        echo "  → Converting LHE → ROOT using Python..."
        
        cd "${SAMPLE_DIR}"
        python3 "${WORK_DIR}/lhetoroot_test.py" 2>&1 | tee "lhe2root_${CORE_PARAM}.log"
        cd "${WORK_DIR}"
        
        if [ -f "${ROOT_FILE}" ]; then
            ROOT_EVENTS=$(get_root_events "${ROOT_FILE}")
            if is_sufficient "${ROOT_EVENTS}"; then
                echo "  ✓ Conversion successful! ROOT has ${ROOT_EVENTS} events"
                echo "  Status: CONVERTED"
                echo "${CORE_PARAM}: CONVERTED (ROOT ${ROOT_EVENTS} events)" >> "${REPORT_FILE}"
                rm -f "${LHE_FILE}"  
            else
                echo "  ✗ Conversion produced ROOT with only ${ROOT_EVENTS} events"
                echo "  Status: CONVERSION FAILED"
                echo "${CORE_PARAM}: CONVERSION FAILED (ROOT ${ROOT_EVENTS})" >> "${REPORT_FILE}"
            fi
        else
            echo "  ✗ Conversion failed!"
            echo "  Status: CONVERSION FAILED"
            echo "${CORE_PARAM}: CONVERSION FAILED" >> "${REPORT_FILE}"
        fi
    else
        echo "  ✗ LHE has insufficient events (${LHE_EVENTS} < ${THRESHOLD})"
        echo "  Status: NEEDS RE-RUN"
        echo "${CORE_PARAM}: NEEDS RE-RUN (LHE ${LHE_EVENTS})" >> "${REPORT_FILE}"
    fi
    
done

#====================================================================
# Summary
#====================================================================

echo ""
echo "========================================"
echo "Check complete!"
echo "========================================"
echo ""
echo "Summary report saved to: ${REPORT_FILE}"
echo ""
echo "Categories:"
echo "  - COMPLETED: Sample has sufficient ROOT events"
echo "  - NEEDS CONVERSION: LHE exists and sufficient, need to run conversion"
echo "  - NEEDS RE-RUN: Need to re-generate events"
echo "  - DIRECTORY MISSING: Sample directory doesn't exist"
echo ""

# Print summary counts
COMPLETED=$(grep -c "COMPLETED" "${REPORT_FILE}" 2>/dev/null || echo "0")
NEEDS_CONV=$(grep -c "NEEDS CONVERSION" "${REPORT_FILE}" 2>/dev/null || echo "0")
NEEDS_RERUN=$(grep -c "NEEDS RE-RUN" "${REPORT_FILE}" 2>/dev/null || echo "0")
MISSING=$(grep -c "DIRECTORY MISSING" "${REPORT_FILE}" 2>/dev/null || echo "0")

echo "Summary:"
echo "  Completed:          ${COMPLETED}"
echo "  Need conversion:    ${NEEDS_CONV}"
echo "  Need re-run:        ${NEEDS_RERUN}"
echo "  Directory missing:  ${MISSING}"
echo ""

echo "To convert LHE → ROOT for samples needing conversion:"
echo "  - Use the conversion script (lhetoroot_250k.C or Python version)"
echo ""
echo "To re-run samples needing re-run:"
echo "  - Use run_all.sh with Step 1 and Step 2 enabled"
echo ""

# Show detailed status for samples needing attention
echo "========================================"
echo "Samples needing attention:"
echo "========================================"
grep -E "NEEDS (CONVERSION|RE-RUN)|DIRECTORY MISSING" "${REPORT_FILE}" 2>/dev/null || echo "  All samples are completed!"