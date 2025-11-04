# TargetFinder 数据复原部署说明

本文档详细说明如何完整复原 TargetFinder 项目的训练数据。

## 环境要求

- Python 3.6+
- 必要的 Python 包：pandas, numpy, h5py, pybedtools 等
- Linux 环境
- 足够的磁盘空间（建议至少 50GB 可用空间）

## 数据复原步骤

### 1. 准备环境

确保已安装必要的 Python 依赖：

```bash
pip install pandas numpy h5py pybedtools
```

### 2. 生成 EP 类型数据

EP 类型数据是最基础的数据集，包含增强子-启动子对的基本特征。

```bash
chmod +x generate_ep_data.sh
./generate_ep_data.sh
```

此脚本将为以下细胞系生成 EP 类型数据：
- GM12878
- HUVEC
- HeLa-S3
- IMR90
- NHEK

### 3. 生成 EEP 类型数据

EEP 类型数据包含额外的增强子特征。

```bash
chmod +x generate_eep_data.sh
./generate_eep_data.sh
```

### 4. 生成 EPW 类型数据

EPW 类型数据包含窗口特征，是最丰富的数据集。

```bash
chmod +x generate_epw_data.sh
./generate_epw_data.sh
```

## 数据生成流程

每种数据类型的生成过程包括以下步骤：

1. **生成增强子数据** (`generate_enhancers.py`)
   - 从 peaks 和 segmentation 数据中识别增强子区域

2. **生成启动子数据** (`generate_promoters.py`)
   - 从 CAGE 数据中识别启动子区域

3. **生成增强子-启动子对** (`generate_pairs.py`)
   - 基于距离和 Hi-C 数据创建增强子-启动子对

4. **生成训练数据** (`generate_training.py`)
   - 提取特征并创建训练数据集

## 输出数据结构

每种数据类型将生成以下文件：

```
[cell_line]/
├── output-[type]/
│   ├── training.h5      # 训练数据集
│   ├── enhancers.bed    # 增强子区域
│   ├── promoters.bed    # 启动子区域
│   ├── pairs.csv        # 增强子-启动子对
│   ├── tss.bed          # 转录起始位点
│   ├── cage.bed.gz      # CAGE 数据
│   ├── peaks.bed.gz     # 峰值数据
│   └── methylation.bed.gz # 甲基化数据
```

其中 `[cell_line]` 是细胞系名称，`[type]` 是数据类型（ep、eep 或 epw）。

## 验证数据完整性

数据生成完成后，可以检查以下文件是否存在：

```bash
# 检查所有细胞系的 EP 类型数据
for cell in GM12878 HUVEC HeLa-S3 IMR90 NHEK; do
    echo "检查 $cell 的 EP 数据..."
    ls -la $cell/output-ep/training.h5
done

# 检查所有细胞系的 EEP 类型数据
for cell in GM12878 HUVEC HeLa-S3 IMR90 NHEK; do
    echo "检查 $cell 的 EEP 数据..."
    ls -la $cell/output-eep/training.h5
done

# 检查所有细胞系的 EPW 类型数据
for cell in GM12878 HUVEC HeLa-S3 IMR90 NHEK; do
    echo "检查 $cell 的 EPW 数据..."
    ls -la $cell/output-epw/training.h5
done
```

## 注意事项

1. 数据生成过程可能需要较长时间，具体取决于计算资源
2. 确保有足够的磁盘空间存储生成的数据
3. 如果脚本运行中断，可以重新运行，脚本会跳过已存在的数据
4. 某些步骤可能会显示 FutureWarning，这些是 pandas 库的警告，不影响数据生成

## 故障排除

如果遇到问题：

1. 检查 Python 环境和依赖包是否正确安装
2. 确保有足够的磁盘空间
3. 检查原始数据文件是否完整
4. 查看脚本输出的错误信息，定位具体问题

## 数据使用

生成的 `training.h5` 文件可以直接用于训练 TargetFinder 模型。每个文件包含特征矩阵和标签，可以使用 h5py 库加载：

```python
import h5py

with h5py.open('GM12878/output-ep/training.h5', 'r') as f:
    X = f['X'][:]  # 特征矩阵
    y = f['y'][:]  # 标签
```