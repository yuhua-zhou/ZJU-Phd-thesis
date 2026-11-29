#!/usr/bin/env bash
# 将 -DESKTOP-FPLDJ00 后缀的最新修订版提升为论文正式版本。
#
# 背景：这些带后缀的文件不是 OneDrive 冲突副本，而是论文当前内容最完整的修订版；
# 不带后缀的同名文件是较早的初稿。本脚本把新版改名覆盖旧稿，并把旧稿留作 .old-draft 备份。
#
# 用法（在仓库根目录执行）：
#     bash script/promote-latest-revision.sh          # 预演，只打印将要执行的操作
#     bash script/promote-latest-revision.sh --apply  # 实际执行
#
# 执行后请重新编译并检查未定义引用：
#     latexmk -C && latexmk -xelatex -outdir=out zjuthesis

set -euo pipefail

SUFFIX="-DESKTOP-FPLDJ00"
APPLY=0
[[ "${1:-}" == "--apply" ]] && APPLY=1

# 仅提升正文源文件；PDF、.json、.gz 等冲突副本不处理。
FILES=(
    "zjuthesis.tex"
    "body/ref.bib"
    "body/graduate/chapters/01_intro.tex"
    "body/graduate/chapters/02_background.tex"
    "body/graduate/chapters/03_bslora.tex"
    "body/graduate/chapters/04_lara.tex"
    "body/graduate/chapters/05_deputy.tex"
    "body/graduate/chapters/06_buddy.tex"
    "body/graduate/chapters/07_conclusion.tex"
    "body/graduate/materials/bslora_floats.tex"
    "body/graduate/materials/lara_floats.tex"
    "body/graduate/materials/deputy_floats.tex"
    "body/graduate/materials/buddy_floats.tex"
    "body/graduate/post/cv.tex"
    "page/graduate/abstract.tex"
    "page/graduate/acknowledgement.tex"
    "page/graduate/term-translation.tex"
)

if [[ ! -f "zjuthesis.tex" ]]; then
    echo "错误：请在仓库根目录执行本脚本。" >&2
    exit 1
fi

missing=0
for f in "${FILES[@]}"; do
    new="${f%.*}${SUFFIX}.${f##*.}"
    if [[ ! -f "$new" ]]; then
        echo "缺少新版文件：$new" >&2
        missing=1
    fi
done
if [[ $missing -eq 1 ]]; then
    echo "存在缺失文件，未做任何改动。" >&2
    exit 1
fi

for f in "${FILES[@]}"; do
    new="${f%.*}${SUFFIX}.${f##*.}"
    if [[ $APPLY -eq 1 ]]; then
        [[ -f "$f" ]] && mv -- "$f" "$f.old-draft"
        mv -- "$new" "$f"
        echo "已提升：$f"
    else
        echo "将执行：$f -> $f.old-draft ；$new -> $f"
    fi
done

if [[ $APPLY -eq 1 ]]; then
    cat <<'EOF'

完成。后续步骤：
  1. 重新编译：latexmk -C && latexmk -xelatex -outdir=out zjuthesis
  2. 检查 out/zjuthesis.log 中的 undefined reference / citation 警告
  3. 确认无误后，删除 *.old-draft 备份，并可将 .gitignore 中的忽略规则恢复为 *-DESKTOP-*
EOF
else
    echo
    echo "以上为预演结果。确认无误后执行：bash script/promote-latest-revision.sh --apply"
fi
