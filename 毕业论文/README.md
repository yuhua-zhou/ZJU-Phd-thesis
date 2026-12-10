# 面向资源受限大语言模型的低秩适配训练与动态推理加速研究

*Low-Rank Adaptation Training and Dynamic Inference Acceleration for Resource-Constrained Large Language Models*

浙江大学博士学位论文 · 计算机科学与技术学院 · 计算机科学与技术专业

- 作者：周煜华
- 导师：潘爱民

## 研究概述

大语言模型在下游微调适配和在线自回归推理阶段均面临严峻的**资源受限**瓶颈（包括适配参数存储与显存容量、在线推理浮点算力 FLOPs 与服务响应时延预算、运行时 KV 缓存显存）。现有的高效化方法大多采用统一、静态的资源配置：所有模块独立维护一套适配参数，所有层使用相同的 LoRA 秩，所有词元和请求执行相同的密集计算图，或深度剪枝在部署前静态固定。

围绕资源受限下大语言模型的**低秩适配训练方法论（科学问题一）**与**动态推理加速计算机制（科学问题二）**两大关键科学问题，本文按"多粒度参数共享 → 层级低秩容量分配 → 词元级动态低秩替代 → 请求级多预算动态深度路由"四个阶段递进展开研究：

| 所属科学问题 | 方法 | 章节 | 解决的子问题与核心技术 |
| :--- | :--- | :--- | :--- |
| **科学问题一：低秩适配训练** | **BSLoRA** | 第 3 章 | **子问题 1.1（跨模块低秩参数多粒度共享）：** 多任务场景下独立 LoRA 参数量随任务数线性增长。将低秩更新解耦为局部私有、层内共享、跨层共享三类并行分量，并提出 SS、GT、KE 三种异构矩阵形状变换算子支持 Attention 与 FFN 跨结构复用。 |
| **科学问题一：低秩适配训练** | **LaRA** | 第 4 章 | **子问题 1.2（非均匀结构状态的层级低秩容量分配）：** 结构化剪枝后各层恢复难度与奇异值谱分布非均匀，固定秩配置造成容量错配。融合层奇异值谱、剪枝比例和层位置编码，以多目标性能评分模型（Scoring Model）结合强化学习秩分配器（Rank Allocator）在训练前生成可跨模型迁移的逐层秩配置。 |
| **科学问题二：动态推理加速** | **Deputy** | 第 5 章 | **子问题 2.1（词元级动态低秩计算替代与混合 KV 缓存）：** 推理期二元跳过丢失模块表示变换并破坏自回归 KV 缓存完整性。复用 LoRA 低秩基并通过最小二乘估计拟合预训练权重构造轻量低秩计算分支，配合混合 KV 缓存协同降低运行时 FLOPs 与缓存存储。 |
| **科学问题二：动态推理加速** | **BUDDY** | 第 6 章 | **子问题 2.2（请求级硬预算约束下的全局动态深度路由）：** 局部分支比例只能软约束平均计算量，且层重要性在解码过程中随上下文持续漂移。通过单次前向硬性 Top-$k$ 选择满足请求级确定性深度预算，复用首层 KV 缓存作为全局上下文信号在解码期在线重规划路径，并结合 GRPO 预算预测器自适应决策计算等级。 |

**关键词**：大语言模型；资源受限；低秩适配训练；参数共享；层级秩分配；动态推理加速；深度预算路由

## 论文结构

| 章节 | 标题 | 源文件 |
| :--- | :--- | :--- |
| 第 1 章 | 绪论 | [01_intro.tex](body/graduate/chapters/01_intro.tex) |
| 第 2 章 | 大语言模型低秩适配训练与动态推理加速相关研究 | [02_background.tex](body/graduate/chapters/02_background.tex) |
| 第 3 章 | 面向多任务部署的多粒度低秩参数共享方法（BSLoRA） | [03_bslora.tex](body/graduate/chapters/03_bslora.tex) |
| 第 4 章 | 面向剪枝模型恢复的层级低秩容量分配方法（LaRA） | [04_lara.tex](body/graduate/chapters/04_lara.tex) |
| 第 5 章 | 面向词元级条件计算的动态低秩替代方法（Deputy） | [05_deputy.tex](body/graduate/chapters/05_deputy.tex) |
| 第 6 章 | 面向多预算约束的全局动态深度路由方法（BUDDY） | [06_buddy.tex](body/graduate/chapters/06_buddy.tex) |
| 第 7 章 | 总结与展望 | [07_conclusion.tex](body/graduate/chapters/07_conclusion.tex) |

## 目录说明

```
.
├── zjuthesis.tex            # 论文入口：个人信息、题目、模板选项、额外宏包
├── zjuthesis.cls            # 模板文档类（未修改）
├── body/
│   ├── ref.bib              # 参考文献库
│   └── graduate/
│       ├── content.tex      # 正文章节引入顺序
│       ├── chapters/        # 第 1–7 章正文
│       ├── materials/       # 各章来自原论文的图表、算法与补充实验
│       └── post/            # 参考文献、附录、作者简历与研究成果
├── page/graduate/           # 封面、摘要、致谢、术语表等前置页面
├── config/                  # 模板格式配置（计算机学院格式：MajorFormat = cs）
├── figure/                  # 模板徽标图片（各章实验插图位于 body/graduate/figures/）
├── fonts/                   # 编译所需字体
└── script/                  # 模板附带脚本
```

需要修改的内容主要在三处：

- **正文**：`body/graduate/chapters/`，各章的图表在 `body/graduate/materials/`
- **摘要、致谢、术语表**：`page/graduate/`
- **作者简历与研究成果**：`body/graduate/post/cv.tex`

## 编译

需要 TeX Live（XeTeX 引擎）以及 `fonts/` 目录下的字体文件。在仓库根目录运行：

```bash
latexmk -xelatex -outdir=out zjuthesis
```

生成的 PDF 位于 `out/zjuthesis.pdf`。`out/` 目录和 LaTeX 中间文件已在 `.gitignore` 中忽略。

使用 VS Code 时，安装 LaTeX Workshop 插件即可，`.vscode/settings.json` 中已配置好同样的 latexmk 编译方式。

模板选项位于 [zjuthesis.tex](zjuthesis.tex) 顶部的 `\documentclass[...]` 中，常用的有：

| 选项 | 当前值 | 说明 |
| :--- | :--- | :--- |
| `BlindReview` | `true` | 盲审版本（隐去个人信息、致谢、简历与各章成果发表说明）；定稿存档时改回 `false` |
| `TwoSide` | `true` | 双面打印排版，章首页位于奇数页 |
| `PrintFilePath` | `false` | 设为 `true` 时在页边打印对应的源文件路径，便于定位 |

## 关于 OneDrive 同步冲突

本仓库位于 OneDrive 同步目录中。发生同步冲突时，OneDrive 会把**本机（`DESKTOP-FPLDJ00`）修改过的文件**改名为 `*-DESKTOP-FPLDJ00.*`，原文件名下留下的是较旧的云端版本。看到这类文件时，应以带后缀的本机版本为准，覆盖原文件后删除副本，而不是直接删除副本。

当前所有正文、图表和配置均已统一为本机版本，旧稿备份与冲突副本已清理（见 `script/finalize-local-version.sh`）。

## 定稿前待处理

- 重新编译并检查未定义引用、图表编号与版式
- 在 `zjuthesis.tex` 中填写 `Grade`（年级）和 `SubmitDate`（提交日期）
- 在 `cv.tex` 中补充出生年月、起止年月与本科院校信息
- 确认学位论文题目是否与近年已有学位论文重复

## 致谢与许可

本论文排版基于 [TheNetAdmin/zjuthesis](https://github.com/TheNetAdmin/zjuthesis) v10.0.1 浙江大学学位论文 LaTeX 模板。模板代码遵循 MIT 协议，见 [LICENSE](LICENSE)；浙江大学校徽及学校文件的版权归浙江大学所有。

论文正文内容版权归作者所有。
