#!/bin/bash

# 批量提取所有样本文件夹的截面值，并动态生成配置
# 用法: 在包含所有样本文件夹的父目录运行

BASE_DIR=$(pwd)
OUTPUT_MASTER="all_cross_sections.txt"
CSV_MASTER="all_cross_sections.csv"
PYTHON_CONFIG="python_config.txt"

echo "批量提取截面值 - 动态适配模式"
echo "基础目录: $BASE_DIR"
echo "=========================================="

# 初始化主输出文件
cat > "$OUTPUT_MASTER" << EOF
# 所有样本的截面值汇总
# 生成时间: $(date)
# 格式: 目录名, 参数类型, 参数值, 截面值, 误差
# ==============================================

EOF

# 初始化CSV文件
echo "Directory,WCType,ParamValue,CrossSection,Error" > "$CSV_MASTER"

# 查找所有包含 gridpack_generation.log 的文件夹
FOLDERS=$(find . -maxdepth 2 -name "gridpack_generation.log" -printf "%h\n" | sort)

if [ -z "$FOLDERS" ]; then
    echo "错误: 未找到包含 gridpack_generation.log 的文件夹"
    exit 1
fi

echo "找到以下文件夹:"
echo "$FOLDERS"
echo "=========================================="

# 存储所有样本信息
declare -A SAMPLE_INFO
declare -A SAMPLE_XS
declare -A SAMPLE_ERROR
SAMPLE_LIST=()
WC_TYPES=()
SM_SAMPLE=""  # 存储SM样本信息

# 处理每个文件夹
for FOLDER in $FOLDERS; do
    cd "$FOLDER" || continue
    
    LOG_FILE="gridpack_generation.log"
    DIR_NAME=$(basename $(pwd))
    
    # 提取参数类型和值
    if [[ $DIR_NAME =~ _([A-Z]+)([0-9]+p[0-9]+)$ ]]; then
        WC_TYPE="${BASH_REMATCH[1]}"
        PARAM_VALUE="${BASH_REMATCH[2]}"
        PARAM_VALUE_DOT="${PARAM_VALUE/p/.}"
    elif [[ $DIR_NAME =~ _([A-Z]+)([0-9]+)$ ]]; then
        WC_TYPE="${BASH_REMATCH[1]}"
        PARAM_VALUE="${BASH_REMATCH[2]}"
        PARAM_VALUE_DOT="$PARAM_VALUE"
    elif [[ $DIR_NAME =~ _SM$ ]]; then
        WC_TYPE="SM"
        PARAM_VALUE="SM"
        PARAM_VALUE_DOT="SM"
    else
        WC_TYPE="UNKNOWN"
        PARAM_VALUE_DOT="UNKNOWN"
    fi
    
    # 提取截面值
    XS_LINE=$(grep -E "Original cross-section" "$LOG_FILE" | head -1)
    
    if [ -n "$XS_LINE" ]; then
        CROSS_SECTION=$(echo "$XS_LINE" | grep -oE '[0-9]+\.[0-9]+' | head -1)
        ERROR=$(echo "$XS_LINE" | grep -oE '[+-][0-9]+\.[0-9]+' | head -1 | sed 's/[+-]//')
        
        if [ -z "$CROSS_SECTION" ]; then
            CROSS_SECTION="N/A"
            ERROR="N/A"
        fi
    else
        CROSS_SECTION="N/A"
        ERROR="N/A"
    fi
    
    # 存储信息
    SAMPLE_LIST+=("$DIR_NAME")
    SAMPLE_INFO["$DIR_NAME,WC_TYPE"]="$WC_TYPE"
    SAMPLE_INFO["$DIR_NAME,PARAM_VALUE"]="$PARAM_VALUE_DOT"
    SAMPLE_XS["$DIR_NAME"]="$CROSS_SECTION"
    SAMPLE_ERROR["$DIR_NAME"]="$ERROR"
    
    # 如果是SM样本，单独存储
    if [ "$WC_TYPE" == "SM" ]; then
        SM_SAMPLE="$DIR_NAME"
    fi
    
    # 记录参数类型（不包括SM）
    if [[ "$WC_TYPE" != "SM" ]] && [[ ! " ${WC_TYPES[@]} " =~ " ${WC_TYPE} " ]]; then
        WC_TYPES+=("$WC_TYPE")
    fi
    
    # 输出到汇总文件
    echo "$DIR_NAME,$WC_TYPE,$PARAM_VALUE_DOT,$CROSS_SECTION,$ERROR" >> "$BASE_DIR/$OUTPUT_MASTER"
    echo "$DIR_NAME,$WC_TYPE,$PARAM_VALUE_DOT,$CROSS_SECTION,$ERROR" >> "$BASE_DIR/$CSV_MASTER"
    
    echo "处理: $DIR_NAME -> $WC_TYPE = $PARAM_VALUE_DOT, XS = $CROSS_SECTION +- $ERROR pb"
    
    cd "$BASE_DIR" || exit
done

echo "=========================================="
echo "总共处理了 ${#SAMPLE_LIST[@]} 个样本"
echo "参数类型: ${WC_TYPES[@]}"
echo "SM样本: $SM_SAMPLE"
echo ""

# 检查SM样本是否存在
if [ -z "$SM_SAMPLE" ]; then
    echo "警告: 未找到SM样本！"
    echo "请确保包含一个以_SM结尾的样本文件夹"
    echo ""
fi

# 生成Python配置 - 按参数类型分组
cat > "$PYTHON_CONFIG" << EOF
# 自动生成的Python配置
# 生成时间: $(date)
# 总样本数: ${#SAMPLE_LIST[@]}
# ============================================

EOF

# 按参数类型分组生成配置
for WC_TYPE in "${WC_TYPES[@]}"; do
    # 收集该类型的所有样本
    TYPE_SAMPLES=()
    TYPE_XS=()
    TYPE_PARAMS=()
    
    for SAMPLE in "${SAMPLE_LIST[@]}"; do
        if [ "${SAMPLE_INFO["$SAMPLE,WC_TYPE"]}" == "$WC_TYPE" ]; then
            TYPE_SAMPLES+=("$SAMPLE")
            TYPE_XS+=("${SAMPLE_XS["$SAMPLE"]}")
            TYPE_PARAMS+=("${SAMPLE_INFO["$SAMPLE,PARAM_VALUE"]}")
        fi
    done
    
    # 如果有SM样本，将其添加到该类型列表的最后
    if [ -n "$SM_SAMPLE" ]; then
        TYPE_SAMPLES+=("$SM_SAMPLE")
        TYPE_XS+=("${SAMPLE_XS["$SM_SAMPLE"]}")
        TYPE_PARAMS+=("SM")
    fi
    
    N_TYPE_SAMPLES=${#TYPE_SAMPLES[@]}
    
    if [ $N_TYPE_SAMPLES -eq 0 ]; then
        continue
    fi
    
    echo "生成 $WC_TYPE 类型配置 (${N_TYPE_SAMPLES}个样本，包含SM)"
    
    # 写入配置头
    if [ "$WC_TYPE" == "${WC_TYPES[0]}" ]; then
        echo "if wcType == \"$WC_TYPE\":" >> "$PYTHON_CONFIG"
    else
        echo "elif wcType == \"$WC_TYPE\":" >> "$PYTHON_CONFIG"
    fi
    
    echo "    nSamples = $N_TYPE_SAMPLES" >> "$PYTHON_CONFIG"
    
    # 生成 sampleNames
    echo "    sampleNames = [" >> "$PYTHON_CONFIG"
    for i in "${!TYPE_SAMPLES[@]}"; do
        SAMPLE_NAME="${TYPE_SAMPLES[$i]}"
        # 提取最后的参数部分
        if [[ $SAMPLE_NAME =~ _([A-Z]+)([0-9]+p[0-9]+)$ ]]; then
            SHORT_NAME="${BASH_REMATCH[1]}${BASH_REMATCH[2]}"
        elif [[ $SAMPLE_NAME =~ _([A-Z]+)([0-9]+)$ ]]; then
            SHORT_NAME="${BASH_REMATCH[1]}${BASH_REMATCH[2]}"
        elif [[ $SAMPLE_NAME =~ _SM$ ]]; then
            SHORT_NAME="SM"
        else
            SHORT_NAME="$SAMPLE_NAME"
        fi
        if [ $i -eq $(($N_TYPE_SAMPLES-1)) ]; then
            echo "        prefix + \"_${SHORT_NAME}\"" >> "$PYTHON_CONFIG"
        else
            echo "        prefix + \"_${SHORT_NAME}\"," >> "$PYTHON_CONFIG"
        fi
    done
    echo "    ]" >> "$PYTHON_CONFIG"
    
    # 生成 sampleLabels
    echo "    sampleLabels = [" >> "$PYTHON_CONFIG"
    for i in "${!TYPE_PARAMS[@]}"; do
        PARAM="${TYPE_PARAMS[$i]}"
        if [ "$PARAM" == "SM" ] || [ "$PARAM" == "UNKNOWN" ] || [ -z "$PARAM" ]; then
            LABEL="SM prediction"
        else
            LABEL="SMEFT c_{${WC_TYPE}} = $PARAM"
        fi
        if [ $i -eq $(($N_TYPE_SAMPLES-1)) ]; then
            echo "        \"$LABEL\"" >> "$PYTHON_CONFIG"
        else
            echo "        \"$LABEL\"," >> "$PYTHON_CONFIG"
        fi
    done
    echo "    ]" >> "$PYTHON_CONFIG"
    
    # 生成 crossSections
    echo -n "    crossSections = [" >> "$PYTHON_CONFIG"
    for i in "${!TYPE_XS[@]}"; do
        XS="${TYPE_XS[$i]}"
        if [ "$XS" == "N/A" ]; then
            XS="0.0"
        fi
        if [ $i -eq $(($N_TYPE_SAMPLES-1)) ]; then
            echo -n "$XS" >> "$PYTHON_CONFIG"
        else
            echo -n "$XS, " >> "$PYTHON_CONFIG"
        fi
    done
    echo "]" >> "$PYTHON_CONFIG"
    
    # 生成 colors - 使用更直接的方法
    echo -n "    colors = [" >> "$PYTHON_CONFIG"
    
    # 定义颜色循环
    COLOR_ARRAY=("ROOT.kRed+1" "ROOT.kGreen+2" "ROOT.kBlue+2" "ROOT.kMagenta+2" 
                 "ROOT.kCyan+2" "ROOT.kOrange+2" "ROOT.kTeal+2" "ROOT.kViolet+2"
                 "ROOT.kPink+2" "ROOT.kYellow+2")
    
    # 直接构建颜色字符串
    COLOR_STR=""
    NON_SM_COUNT=$((N_TYPE_SAMPLES - 1))
    
    # 为非SM样本分配颜色
    for ((i=0; i<NON_SM_COUNT; i++)); do
        COLOR_INDEX=$((i % ${#COLOR_ARRAY[@]}))
        if [ -z "$COLOR_STR" ]; then
            COLOR_STR="${COLOR_ARRAY[$COLOR_INDEX]}"
        else
            COLOR_STR="${COLOR_STR}, ${COLOR_ARRAY[$COLOR_INDEX]}"
        fi
    done
    
    # 添加SM样本的黑色
    if [ -z "$COLOR_STR" ]; then
        COLOR_STR="ROOT.kBlack"
    else
        COLOR_STR="${COLOR_STR}, ROOT.kBlack"
    fi
    
    echo -n "$COLOR_STR" >> "$PYTHON_CONFIG"
    echo "]" >> "$PYTHON_CONFIG"
    
    echo "" >> "$PYTHON_CONFIG"
done

# 添加误差信息
cat >> "$PYTHON_CONFIG" << EOF
# ============================================
# 截面值误差信息 (仅供参考):
EOF

for SAMPLE in "${SAMPLE_LIST[@]}"; do
    XS="${SAMPLE_XS["$SAMPLE"]}"
    ERR="${SAMPLE_ERROR["$SAMPLE"]}"
    WC_TYPE="${SAMPLE_INFO["$SAMPLE,WC_TYPE"]}"
    PARAM="${SAMPLE_INFO["$SAMPLE,PARAM_VALUE"]}"
    echo "#   $SAMPLE: $XS +- $ERR pb ($WC_TYPE = $PARAM)" >> "$PYTHON_CONFIG"
done

cat >> "$PYTHON_CONFIG" << EOF
# ============================================

# 使用说明:
# 1. 检查 sampleNames 和 sampleLabels 是否正确
# 2. SM样本已自动添加到每个参数类型的最后，并使用黑色
# 3. 其他样本使用原有的颜色配置
# 4. 截面值已自动从日志文件中提取
EOF

echo ""
echo "生成的文件:"
echo "  1. $OUTPUT_MASTER - 所有样本的汇总信息"
echo "  2. $CSV_MASTER - CSV格式，方便导入Excel"
echo "  3. $PYTHON_CONFIG - Python配置格式 (动态适配)"

echo ""
echo "生成的Python配置预览:"
echo "=========================================="
head -80 "$PYTHON_CONFIG"
if [ $(wc -l < "$PYTHON_CONFIG") -gt 80 ]; then
    echo "... (共 $(wc -l < "$PYTHON_CONFIG") 行)"
fi
echo "=========================================="

echo ""
echo "配置已生成，包含 ${#SAMPLE_LIST[@]} 个样本，分为 ${#WC_TYPES[@]} 个参数类型"
echo "每个参数类型都自动包含了SM样本"