# #!/bin/bash
# #===============================================================================
# # Auto-run script for draw_hb_hw_test.py
# #===============================================================================

# echo "=========================================="
# echo "Starting draw_hb_hw_test.py auto-run"
# echo "=========================================="

# # Check if ROOT is available
# if ! command -v root &> /dev/null; then
#     echo "Error: ROOT not found. Please source ROOT first."
#     echo "Example: source /cvmfs/sft.cern.ch/lcg/views/LCG_102/x86_64-centos7-gcc11-opt/setup.sh"
#     exit 1
# fi

# # Check if Python script exists
# if [ ! -f "draw_hb_hw_test.py" ]; then
#     echo "Error: draw_hb_hw_test.py not found in current directory"
#     exit 1
# fi

# # Check if sample directories exist
# echo ""
# echo "Checking sample directories..."
# for sample in ZH_Hto2B_Zto2L_SMEFTsim_topU3l_HB0p9 \
#               ZH_Hto2B_Zto2L_SMEFTsim_topU3l_HB0p45 \
#               ZH_Hto2B_Zto2L_SMEFTsim_topU3l_HB0p18 \
#               ZH_Hto2B_Zto2L_SMEFTsim_topU3l_HB1p35 \
#               ZH_Hto2B_Zto2L_SMEFTsim_topU3l_HW0p4 \
#               ZH_Hto2B_Zto2L_SMEFTsim_topU3l_HW0p16 \
#               ZH_Hto2B_Zto2L_SMEFTsim_topU3l_SM; do
#     if [ -d "$sample" ]; then
#         if [ -f "$sample/ZH_analysis.root" ]; then
#             echo "  ✓ $sample/ZH_analysis.root found"
#         else
#             echo "  ✗ $sample/ZH_analysis.root NOT found"
#         fi
#     fi
# done

# echo ""
# echo "=========================================="
# echo "Running for HB samples..."
# echo "=========================================="
# python3 draw_hb_hw_test.py HB

# if [ $? -ne 0 ]; then
#     echo "Error: HB execution failed"
#     exit 1
# fi

# echo ""
# echo "=========================================="
# echo "Running for HW samples..."
# echo "=========================================="
# python3 draw_hb_hw_test.py HW

# if [ $? -ne 0 ]; then
#     echo "Error: HW execution failed"
#     exit 1
# fi

# echo ""
# echo "=========================================="
# echo "All tasks completed successfully!"
# echo "Output files generated:"
# echo "  - ratio_hpt_HB_norm.txt"
# echo "  - ratio_hpt_HB_nonorm.txt"
# echo "  - ratio_hpt_HW_norm.txt"
# echo "  - ratio_hpt_HW_nonorm.txt"
# echo "  - *_distribution_normHB.png"
# echo "  - *_distribution_nonormHB.png"
# echo "  - *_distribution_normHW.png"
# echo "  - *_distribution_nonormHW.png"
# echo "=========================================="


#!/bin/bash
#===============================================================================
# Auto-run script for draw_hb_hw_test.py
#===============================================================================

# Define all HB samples (35 samples including checked ones)
HB_SAMPLES=(
   # "HB0p01"
    "HB0p0848"
    "HB0p1595"
    "HB0p18"     # check 一下
    "HB0p2343"
    "HB0p309"
    "HB0p3838"
    "HB0p4585"
    "HB0p45"     # check 一下
    "HB0p5333"
    "HB0p608"
    "HB0p6828"
    "HB0p7575"
    "HB0p8323"
    "HB0p907"
    "HB0p9818"
    "HB0p9"      # check 一下
    "HB1p0565"
    "HB1p1313"
    "HB1p206"
    "HB1p2808"
    "HB1p3555"
    "HB1p35"     # check 一下
    "HB1p4303"
    "HB1p505"
    "HB1p5798"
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

# Define all HW samples (34 samples including checked ones)
HW_SAMPLES=(
    # "HW0p005"
    # "HW0p0424"
    # "HW0p0798"
    # "HW0p1171"
    # "HW0p1545"
    # "HW0p16"     ## check 一下
    # "HW0p1919"
    # "HW0p2293"
    # "HW0p2666"
    # "HW0p304"
    # "HW0p3414"
    # "HW0p3788"
    # "HW0p4161"
    # "HW0p4535"
    # "HW0p4909"
    # "HW0p4"      ### check 一下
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

echo "=========================================="
echo "Starting draw_hb_hw_test.py auto-run"
echo "=========================================="

# Check if ROOT is available
if ! command -v root &> /dev/null; then
    echo "Error: ROOT not found. Please source ROOT first."
    echo "Example: source /cvmfs/sft.cern.ch/lcg/views/LCG_102/x86_64-centos7-gcc11-opt/setup.sh"
    exit 1
fi

# Check if Python script exists
if [ ! -f "draw_hb_hw_test.py" ]; then
    echo "Error: draw_hb_hw_test.py not found in current directory"
    exit 1
fi

# Function to check sample directories
check_samples() {
    local sample_type=$1
    shift
    local samples=("$@")
    
    echo ""
    echo "Checking $sample_type sample directories..."
    local found_count=0
    local missing_count=0
    
    for sample in "${samples[@]}"; do
        # Construct the full directory name based on sample type
        if [ "$sample_type" = "HB" ]; then
            dir_name="ZH_Hto2B_Zto2L_SMEFTsim_topU3l_${sample}"
        else
            dir_name="ZH_Hto2B_Zto2L_SMEFTsim_topU3l_${sample}"
        fi
        
        if [ -d "$dir_name" ]; then
            if [ -f "$dir_name/ZH_analysis.root" ]; then
                echo "  ✓ $dir_name/ZH_analysis.root found"
                ((found_count++))
            else
                echo "  ✗ $dir_name/ZH_analysis.root NOT found"
                ((missing_count++))
            fi
        else
            echo "  ✗ $dir_name directory NOT found"
            ((missing_count++))
        fi
    done
    
    echo ""
    echo "Summary: $found_count found, $missing_count missing"
}

# Check HB samples
check_samples "HB" "${HB_SAMPLES[@]}"

# Check HW samples
# check_samples "HW" "${HW_SAMPLES[@]}"

echo ""
echo "=========================================="
echo "Running for HB samples..."
echo "=========================================="
python3 draw_hb_hw_test.py HB

if [ $? -ne 0 ]; then
    echo "Error: HB execution failed"
    exit 1
fi

echo ""
echo "=========================================="
echo "Running for HW samples..."
echo "=========================================="
python3 draw_hb_hw_test.py HW

if [ $? -ne 0 ]; then
    echo "Error: HW execution failed"
    exit 1
fi

echo ""
echo "=========================================="
echo "All tasks completed successfully!"
echo "=========================================="
echo "Output files generated:"
echo "  - ratio_hpt_HB_norm.txt"
echo "  - ratio_hpt_HB_nonorm.txt"
echo "  - ratio_hpt_HW_norm.txt"
echo "  - ratio_hpt_HW_nonorm.txt"
echo "  - *_distribution_normHB.png"
echo "  - *_distribution_nonormHB.png"
echo "  - *_distribution_normHW.png"
echo "  - *_distribution_nonormHW.png"
echo "=========================================="