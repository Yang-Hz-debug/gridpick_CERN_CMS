import os
import glob
import re

def modify_cards():
    # 查找所有ZH_Hto2B_Zto2L_开头的文件夹
    folders = glob.glob("ZH_*")
    
    if not folders:
        print("未找到ZH_Hto2B_Zto2L_开头的文件夹")
        return
    
    for folder in folders:
        print(f"处理文件夹: {folder}")
        
        # 处理proc_card.dat文件
        proc_card_path = os.path.join(folder, f"{folder}_proc_card.dat")
        if os.path.exists(proc_card_path):
            modify_proc_card(proc_card_path)
        else:
            print(f"  未找到文件: {proc_card_path}")
        
        # 处理run_card.dat文件
        run_card_path = os.path.join(folder, f"{folder}_run_card.dat")
        if os.path.exists(run_card_path):
            modify_run_card(run_card_path)
        else:
            print(f"  未找到文件: {run_card_path}")

def modify_proc_card(file_path):
    """修改proc_card.dat文件，只移除'ALL<=99'本身"""
    try:
        with open(file_path, 'r') as file:
            content = file.read()
        
        # 只移除ALL<=99本身，不改变其他内容
        # 使用正则表达式精确匹配ALL<=99，确保不会误删其他内容
        new_content = re.sub(r'ALL<=99', '', content)
        
        with open(file_path, 'w') as file:
            file.write(new_content)
        
        print(f"  已修改: {file_path} - 移除了所有'ALL<=99'")
        
    except Exception as e:
        print(f"  处理文件{file_path}时出错: {e}")

def modify_run_card(file_path):
    """修改run_card.dat文件，包括auto_ptj_mjj和cut_decays的设置"""
    try:
        with open(file_path, 'r') as file:
            content = file.read()
        
        # 修改1: 将auto_ptj_mjj的设置从F改为T
        pattern1 = r'F\s*=\s*auto_ptj_mjj\s*! Automatic setting of ptj and mjj'
        replacement1 = r'T  = auto_ptj_mjj  ! Automatic setting of ptj and mjj'
        content = re.sub(pattern1, replacement1, content)
        
        # 修改2: 将cut_decays的设置从T改为F
        pattern2 = r'T\s*=\s*cut_decays\s*! Cut decay products'
        replacement2 = r'F  = cut_decays    ! Cut decay products'
        content = re.sub(pattern2, replacement2, content)
        
        # 修改3: 将xqcut从10改为0
        pattern3 = r'(\s*)10\s*=\s*xqcut'
        replacement3 = r'\1 0   = xqcut'
        content = re.sub(pattern3, replacement3, content)
        
        # 修改4: 将ickkw从1改为0
        pattern4 = r'(\s*)1\s*=\s*ickkw'
        replacement4 = r'\1 0   = ickkw'
        content = re.sub(pattern4, replacement4, content)

        with open(file_path, 'w') as file:
            file.write(content)
        
        print(f"  已修改: {file_path} - 将auto_ptj_mjj从F改为T，cut_decays从T改为F")
        
    except Exception as e:
        print(f"  处理文件{file_path}时出错: {e}")

if __name__ == "__main__":
    modify_cards()
    print("所有文件处理完成！")