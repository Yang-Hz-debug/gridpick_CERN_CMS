#!/bin/bash

# 存储参数
FAILED_HW=()
FAILED_HB=()
FAILED_HWB=()
SUCCESS_HW=()
SUCCESS_HB=()
SUCCESS_HWB=()
SUCCESS_SM=()

echo "正在检测当前目录下的err文件..."

# 获取当前目录所有err文件
for err_file in *.err; do
    sleep 0.02
    # 跳过如果没有err文件
    [ -e "$err_file" ] || continue
    
    # 从文件名提取参数名
    param=""
    param_type=""
    
    if [[ "$err_file" =~ _+(HW[0-9]+p[0-9]+[0-9]*) ]]; then
        param="${BASH_REMATCH[1]}"
        param_type="HW"
    elif [[ "$err_file" =~ _+(HB[0-9]+p[0-9]+[0-9]*) ]]; then
        param="${BASH_REMATCH[1]}"
        param_type="HB"
    elif [[ "$err_file" =~ _+(HWB[0-9]+p[0-9]+[0-9]*) ]]; then
        param="${BASH_REMATCH[1]}"
        param_type="HWB"
    elif [[ "$err_file" =~ _SM_ ]]; then
        param="SM"
        param_type="SM"
    else
        echo "    警告: 无法从文件名提取参数: $err_file"
        continue
    fi
    
    # 检查是否包含 "Directory not empty" 错误
    if grep -q "Directory not empty" "$err_file"; then
        echo "  [FAILED] $err_file -> $param"
        # 分类存储失败的参数
        case "$param_type" in
            "HW") FAILED_HW+=("$param") ;;
            "HB") FAILED_HB+=("$param") ;;
            "HWB") FAILED_HWB+=("$param") ;;
        esac
    else
        echo "  [SUCCESS] $err_file -> $param"
        # 分类存储成功的参数
        case "$param_type" in
            "HW") SUCCESS_HW+=("$param") ;;
            "HB") SUCCESS_HB+=("$param") ;;
            "HWB") SUCCESS_HWB+=("$param") ;;
            "SM") SUCCESS_SM+=("$param") ;;
        esac
    fi
done

# 输出结果
echo ""
echo "==================== 检测完成 ===================="
echo ""
echo "--- 成功任务统计 ---"
echo "HW成功数量: ${#SUCCESS_HW[@]}"
echo "HB成功数量: ${#SUCCESS_HB[@]}"
echo "HWB成功数量: ${#SUCCESS_HWB[@]}"
echo "SM成功数量: ${#SUCCESS_SM[@]}"
echo ""
echo "--- 失败任务统计 ---"
echo "HW失败数量: ${#FAILED_HW[@]}"
echo "HB失败数量: ${#FAILED_HB[@]}"
echo "HWB失败数量: ${#FAILED_HWB[@]}"
echo ""

# 输出所有参数列表
echo "==================== 所有参数列表 ===================="
echo ""

# 成功的参数
if [ ${#SUCCESS_HW[@]} -gt 0 ] || [ ${#SUCCESS_HB[@]} -gt 0 ] || [ ${#SUCCESS_HWB[@]} -gt 0 ] || [ ${#SUCCESS_SM[@]} -gt 0 ]; then
    echo "SUCCESS_PARAMS=("
    for param in "${SUCCESS_HW[@]}"; do
        echo "    \"$param\"  # HW"
    done
    for param in "${SUCCESS_HB[@]}"; do
        echo "    \"$param\"  # HB"
    done
    for param in "${SUCCESS_HWB[@]}"; do
        echo "    \"$param\"  # HWB"
    done
    for param in "${SUCCESS_SM[@]}"; do
        echo "    \"$param\"  # SM"
    done
    echo ")"
else
    echo "SUCCESS_PARAMS=()"
fi

echo ""

# 失败的参数
if [ ${#FAILED_HW[@]} -gt 0 ] || [ ${#FAILED_HB[@]} -gt 0 ] || [ ${#FAILED_HWB[@]} -gt 0 ]; then
    echo "FAILED_PARAMS=("
    for param in "${FAILED_HW[@]}"; do
        echo "    \"$param\"  # HW"
    done
    for param in "${FAILED_HB[@]}"; do
        echo "    \"$param\"  # HB"
    done
    for param in "${FAILED_HWB[@]}"; do
        echo "    \"$param\"  # HWB"
    done
    echo ")"
else
    echo "FAILED_PARAMS=()"
fi

echo ""

# 生成 missing_params.txt（保持原有格式）
cat > missing_params.txt << EOF
# 失败的参数列表
# 生成时间: $(date)

HW_PARAMS=(
$(for param in "${FAILED_HW[@]}"; do echo "    \"$param\""; done)
)

HB_PARAMS=(
$(for param in "${FAILED_HB[@]}"; do echo "    \"$param\""; done)
)

HWB_PARAMS=(
$(for param in "${FAILED_HWB[@]}"; do echo "    \"$param\""; done)
)

# 统计信息
HW失败数量: ${#FAILED_HW[@]}
HB失败数量: ${#FAILED_HB[@]}
HWB失败数量: ${#FAILED_HWB[@]}
EOF

# 生成删除命令
echo ""
echo "==================== 删除命令 ===================="
echo "以下是可以删除失败任务的命令："
echo ""

# 创建删除命令文件
cat > rm_commands.txt << EOF
#!/bin/bash
# 删除失败的任务目录
# 生成时间: $(date)

EOF

# 生成HW删除命令
if [ ${#FAILED_HW[@]} -gt 0 ]; then
    echo "# HW参数删除命令:" >> rm_commands.txt
    for param in "${FAILED_HW[@]}"; do
        echo "rm -rf ../ZH_Hto2B_Zto2L_SMEFTsim_topU3l_${param}*" >> rm_commands.txt
    done
    echo "" >> rm_commands.txt
fi

# 生成HB删除命令
if [ ${#FAILED_HB[@]} -gt 0 ]; then
    echo "# HB参数删除命令:" >> rm_commands.txt
    for param in "${FAILED_HB[@]}"; do
        echo "rm -rf ../ZH_Hto2B_Zto2L_SMEFTsim_topU3l_${param}*" >> rm_commands.txt
    done
    echo "" >> rm_commands.txt
fi

# 生成HWB删除命令
if [ ${#FAILED_HWB[@]} -gt 0 ]; then
    echo "# HWB参数删除命令:" >> rm_commands.txt
    for param in "${FAILED_HWB[@]}"; do
        echo "rm -rf ../ZH_ZToLL_1j_SMEFTsim_topU3l_${param}*" >> rm_commands.txt
    done
    echo "" >> rm_commands.txt
fi

# 显示删除命令
if [ ${#FAILED_HW[@]} -gt 0 ] || [ ${#FAILED_HB[@]} -gt 0 ] || [ ${#FAILED_HWB[@]} -gt 0 ]; then
    for param in "${FAILED_HW[@]}"; do
        echo "rm -rf ../ZH_Hto2B_Zto2L_SMEFTsim_topU3l_${param}*"
    done
    for param in "${FAILED_HB[@]}"; do
        echo "rm -rf ../ZH_Hto2B_Zto2L_SMEFTsim_topU3l_${param}*"
    done
    for param in "${FAILED_HWB[@]}"; do
        echo "rm -rf ../ZH_ZToLL_1j_SMEFTsim_topU3l_${param}*"
    done
else
    echo "没有需要删除的任务"
fi

# 保存完整报告到文件
cat > full_report.txt << EOF
====================================
完整参数检测报告
生成时间: $(date)
====================================

成功任务统计:
- HW: ${#SUCCESS_HW[@]}
- HB: ${#SUCCESS_HB[@]}
- HWB: ${#SUCCESS_HWB[@]}
- SM: ${#SUCCESS_SM[@]}

失败任务统计:
- HW: ${#FAILED_HW[@]}
- HB: ${#FAILED_HB[@]}
- HWB: ${#FAILED_HWB[@]}

====================================
成功参数列表:
====================================
$(for param in "${SUCCESS_HW[@]}"; do echo "  $param (HW)"; done)
$(for param in "${SUCCESS_HB[@]}"; do echo "  $param (HB)"; done)
$(for param in "${SUCCESS_HWB[@]}"; do echo "  $param (HWB)"; done)
$(for param in "${SUCCESS_SM[@]}"; do echo "  $param (SM)"; done)

====================================
失败参数列表:
====================================
$(for param in "${FAILED_HW[@]}"; do echo "  $param (HW)"; done)
$(for param in "${FAILED_HB[@]}"; do echo "  $param (HB)"; done)
$(for param in "${FAILED_HWB[@]}"; do echo "  $param (HWB)"; done)

====================================
删除命令:
====================================
$(for param in "${FAILED_HW[@]}"; do echo "rm -rf ../ZH_Hto2B_Zto2L_SMEFTsim_topU3l_${param}*"; done)
$(for param in "${FAILED_HB[@]}"; do echo "rm -rf ../ZH_Hto2B_Zto2L_SMEFTsim_topU3l_${param}*"; done)
$(for param in "${FAILED_HWB[@]}"; do echo "rm -rf ../ZH_ZToLL_1j_SMEFTsim_topU3l_${param}*"; done)
EOF

echo ""
echo "结果已保存到:"
echo "  - missing_params.txt (失败的参数分类)"
echo "  - rm_commands.txt (删除命令)"
echo "  - full_report.txt (完整报告，包含成功和失败的所有参数)"
echo ""
echo "要执行删除，请运行: bash rm_commands.txt"