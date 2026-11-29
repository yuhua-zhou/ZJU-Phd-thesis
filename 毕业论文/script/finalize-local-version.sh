#!/usr/bin/env bash
# 统一为本机（DESKTOP-FPLDJ00）的本地版本，并删除旧版本与 OneDrive 冲突副本。
#
# 背景：OneDrive 同步冲突时，本机修改过的文件被改名为 *-DESKTOP-FPLDJ00.*，
# 原文件名下留下的是较旧的云端版本。正文 .tex/.bib 已由 promote-latest-revision.sh 换回；
# 本脚本处理剩余的两张图，并清理旧稿备份和冲突副本。
#
# 用法（在 毕业论文 目录下执行）：
#     bash script/finalize-local-version.sh          # 预演，只打印将执行的操作
#     bash script/finalize-local-version.sh --apply  # 实际执行
#
# 被删除的旧稿仍可从上层 毕业材料 仓库的 git 历史中找回。

set -euo pipefail

APPLY=0
[[ "${1:-}" == "--apply" ]] && APPLY=1

if [[ ! -f "zjuthesis.tex" ]]; then
    echo "错误：请在 毕业论文 目录下执行本脚本。" >&2
    exit 1
fi

run() {
    if [[ $APPLY -eq 1 ]]; then
        "$@"
        echo "已执行：$*"
    else
        echo "将执行：$*"
    fi
}

# 1. 本机版本覆盖原文件名下的旧版图片（本机版为竖排版式）。
#    VS Code 配置同理：本机版写明了 latexmk 的绝对路径。
for pair in \
    "body/graduate/figures/bslora/motivation-DESKTOP-FPLDJ00.pdf:body/graduate/figures/bslora/motivation.pdf" \
    "body/graduate/figures/deputy/teaser-DESKTOP-FPLDJ00.pdf:body/graduate/figures/deputy/teaser.pdf" \
    ".vscode/settings-DESKTOP-FPLDJ00.json:.vscode/settings.json"
do
    src="${pair%%:*}"; dst="${pair##*:}"
    if [[ -f "$src" ]]; then
        run mv -f -- "$src" "$dst"
    else
        echo "跳过（已处理或不存在）：$src"
    fi
done

# 2. 图片引用改回原文件名。
for f in body/graduate/chapters/03_bslora.tex body/graduate/materials/deputy_floats.tex; do
    if grep -q -- '-DESKTOP-FPLDJ00\.pdf' "$f"; then
        run sed -i 's/-DESKTOP-FPLDJ00\.pdf/.pdf/g' "$f"
    fi
done

# 3. 删除旧稿备份（.old-draft）。
while IFS= read -r -d '' f; do
    run rm -f -- "$f"
done < <(find . -name '*.old-draft' -not -path './.git/*' -print0)

# 4. 删除其余 OneDrive 冲突副本（编译产物、VS Code 配置等；本地配置已写回 settings.json）。
while IFS= read -r -d '' f; do
    run rm -f -- "$f"
done < <(find . -name '*-DESKTOP-FPLDJ00*' -not -path './.git/*' -print0)

if [[ $APPLY -eq 1 ]]; then
    left=$(find . \( -name '*-DESKTOP-*' -o -name '*.old-draft' \) -not -path './.git/*' | wc -l)
    echo
    echo "完成。剩余冲突副本/旧稿数量：$left"
    echo "后续：latexmk -C && latexmk -xelatex -outdir=out zjuthesis"
else
    echo
    echo "以上为预演结果。确认无误后执行：bash script/finalize-local-version.sh --apply"
fi
