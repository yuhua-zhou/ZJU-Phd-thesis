# 大语言模型多粒度自适应资源管理方法研究：从参数共享到预算调度

*Multi-Granularity Adaptive Resource Management for Large Language Models: From Parameter Sharing to Budget Scheduling*

浙江大学博士学位论文 · 计算机科学与技术学院 · 计算机科学与技术专业

- 作者：周煜华
- 导师：潘爱民

## 研究概述

大语言模型在适配和推理阶段都面临参数存储、显存、计算量和服务时延等资源约束。现有的高效化方法大多采用统一、静态的资源配置：所有层使用相同的 LoRA 秩，每个任务单独维护一套适配参数，所有输入走同一张计算图，深度剪枝在部署前就固定下来。这些做法默认不同层、不同模块、不同词元和不同生成阶段的资源需求大致相同。

本文的出发点正好相反：大语言模型内部的资源需求是**非均匀**的，并且会随模型结构、输入内容和自回归上下文**动态变化**。围绕这一点，本文从参数资源和计算资源两个层面展开研究，按"共享 → 分配 → 选择 → 调度"四个阶段递进：

| 阶段 | 方法 | 章节 | 资源粒度 | 解决的问题 |
| :--- | :--- | :--- | :--- | :--- |
| 共享 | **BSLoRA** | 第 3 章 | 参数 | 多任务场景下 LoRA 参数量随任务数线性增长。将 LoRA 更新分解为局部、层内共享、层间共享三类低秩分量，并用形状变换支持 Attention、FFN 等维度不同的模块之间的共享。 |
| 分配 | **LaRA** | 第 4 章 | 层级容量（秩） | 不同层对低秩容量的需求存在差异（尤其在结构化剪枝后各层恢复难度显著不同），固定秩的 LoRA 配置效率低。基于层奇异值谱、剪枝比例和层位置编码，以性能评分模型（Scoring Model）近似候选配置的多任务表现，再由秩分配器（Rank Allocator）在参数预算约束下生成逐层秩配置。 |
| 选择 | **Deputy** | 第 5 章 | 词元 / 模块计算 | 推理时静态计算图在词元级上存在浪费。轻量决策模块让每个词元在完整计算、低秩计算和跳过之间选择；低秩分支复用 LoRA 低秩基并通过最小二乘估计拟合预训练权重，配合混合 KV 缓存维持自回归缓存完整性并降低缓存存储。 |
| 调度 | **BUDDY** | 第 6 章 | 全局网络深度 | 局部分支比例只能约束平均计算量，且层重要性在解码过程中随上下文持续变化。按请求级预算确定性地执行 Top-$k$ 层，复用首层 KV 缓存作为全局上下文信号在解码中在线重规划执行层；未指定预算时由基于 GRPO 训练的预算预测器自动选择深度预算。 |

**关键词**：大语言模型；状态条件化资源配置；参数高效微调；结构化剪枝恢复；动态推理；深度预算路由

## 论文结构

| 章节 | 标题 | 源文件 |
| :--- | :--- | :--- |
| 第 1 章 | 绪论 | [01_intro.tex](body/graduate/chapters/01_intro.tex) |
| 第 2 章 | 大语言模型高效适配与动态推理相关研究 | [02_background.tex](body/graduate/chapters/02_background.tex) |
| 第 3 章 | 面向多任务适配的多粒度低秩参数共享方法（BSLoRA） | [03_bslora.tex](body/graduate/chapters/03_bslora.tex) |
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
