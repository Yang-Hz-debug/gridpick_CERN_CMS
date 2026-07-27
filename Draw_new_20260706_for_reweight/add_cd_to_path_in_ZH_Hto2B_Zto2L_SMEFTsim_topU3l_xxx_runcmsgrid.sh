#!/bin/bash

# 脚本用于在 runcmsgrid.sh 的 #!/bin/bash 后面添加 cd 到其所在目录

# 查找所有 ZH_Hto2B_Zto2L_SMEFTsim_topU3l_* 目录下的 runcmsgrid.sh 文件
for dir in ZH_Hto2B_Zto2L_SMEFTsim_topU3l_*/; do
    if [ -f "${dir}runcmsgrid.sh" ]; then
        script_path="${dir}runcmsgrid.sh"
        sed -i '/\/eos\/user\/h\/haozhong\/genNANOAOD_SMEFT_gridpick/d' "$script_path"
        sed -i '/^sed -i.*runcmsgrid.sh/d' "$script_path"
        # 获取脚本的绝对路径
        abs_path=$(cd "$(dirname "$script_path")" && pwd)
        
        echo "处理文件: $script_path"
        echo "绝对路径: $abs_path"
        
        # 创建临时文件
        temp_file=$(mktemp)
        
        # 读取原文件，在 #!/bin/bash 后面添加 cd 命令
        added=false
        while IFS= read -r line; do
            if [[ "$line" == "#!/bin/bash"* ]] && [ "$added" = false ]; then
                echo "$line"
                echo "cd $abs_path"
                added=true
            else
                echo "$line"
            fi
        done < "$script_path" > "$temp_file"
        
        # 替换原文件
        mv "$temp_file" "$script_path"
        chmod +x "$script_path"
        
        echo "已更新: $script_path"
        echo "---"
    fi
done

echo "所有脚本处理完成！"