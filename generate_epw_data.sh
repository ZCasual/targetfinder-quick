#!/bin/bash

# 为所有细胞系生成EPW类型数据的脚本
cell_lines=("GM12878" "HUVEC" "HeLa-S3" "IMR90" "NHEK")

for cell_line in "${cell_lines[@]}"; do
    echo "=== 正在为 $cell_line 生成EPW类型数据 ==="
    
    # 如果数据已存在，跳过
    if [ -f "$cell_line/output-epw/training.h5" ]; then
        echo "$cell_line EPW数据已存在，跳过..."
        continue
    fi
    
    # 生成增强子数据
    echo "生成增强子数据..."
    python generate_enhancers.py $cell_line/epw.json
    
    # 生成启动子数据
    echo "生成启动子数据..."
    python generate_promoters.py $cell_line/epw.json
    
    # 生成配对数据
    echo "生成配对数据..."
    python generate_pairs.py $cell_line/epw.json
    
    # 生成训练数据
    echo "生成训练数据..."
    python generate_training.py $cell_line/epw.json
    
    echo "$cell_line EPW数据生成完成!"
    echo
done