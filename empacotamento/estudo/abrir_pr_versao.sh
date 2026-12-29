#!/usr/bin/env bash
# Abre (ou reusa) o PR que leva o versao.toml novo para o main.
# Uso: abrir_pr_versao.sh <tag-do-open-notebook>
set -euo pipefail

tag=${1:?informe a tag do open-notebook}
branch="estudo/open-notebook-$tag"

git config user.name 'github-actions[bot]'
git config user.email 'github-actions[bot]@users.noreply.github.com'

if git ls-remote --exit-code --heads origin "$branch" >/dev/null 2>&1; then
  echo "branch $branch já existe"
else
  git switch -c "$branch"
  git add empacotamento/estudo/versao.toml
  if git diff --cached --quiet; then
    echo "versao.toml já está no main"
    exit 0
  fi
  git commit -m "chore(estudo): open-notebook $tag"
  git push origin HEAD
fi

existente=$(gh pr list --head "$branch" --state open --json number --jq '.[0].number // empty')
if [ -n "$existente" ]; then
  echo "PR #$existente já aberto para $branch"
  exit 0
fi

gh pr create --head "$branch" --fill --title "chore(estudo): open-notebook $tag"
