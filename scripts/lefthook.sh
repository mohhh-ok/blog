#!/bin/sh
# git の hook（lefthook install が張る .git/hooks/*）が呼ぶ lefthook を探して実行する。
# lefthook.yml には次の形で書く:
#   lefthook: '"$(git rev-parse --path-format=absolute --git-common-dir)/../scripts/lefthook.sh"'
# hook の雛形はこの値を `test -n "<値>"` と `<値> "$@"` にそのまま埋める。外側の ' ' は YAML の
# 引用、内側の " " はシェルの引用で、パスに空白があっても 1 語で呼ぶために要る。test -n の側では
# `""$(...)...""` と二重になるが、空白の無いパスでは常に真になるだけで害は無い。
# 指すのは主の作業ツリー（git の共通ディレクトリの親）のこのスクリプトで、コミットしている
# checkout のものではない。このスクリプトを含まない古いブランチの worktree からのコミットも動かすため。
#
# lefthook 2.x の lefthook install は、install した checkout の lefthook の絶対パスを、全 worktree が
# 共有する hook に書く（evilmartians/lefthook #1398）。その checkout を消すとほかの checkout の
# コミットが止まるので、hook には checkout に依らないこのスクリプトを書かせ、実体は毎回ここで探す。
# 探す順: コミットしている checkout の node_modules → 主の作業ツリーの node_modules → PATH。
#
# lefthook は lefthook.yml が前回の install と違うと、実行のたびに hook を張り直す。この行を含まない
# 古いブランチの worktree でコミットすると、その古い設定で張り直され、hook がこのスクリプトを呼ばない形に
# 戻るので、run に --no-auto-install を付けて張り直しを止める（環境変数 LEFTHOOK_NO_AUTO_INSTALL は
# 2.2.3 より前の lefthook に無く、古いブランチの node_modules の lefthook では効かない）。lefthook.yml に
# hook の種類を足したときは、主の作業ツリーで install（package.json の prepare）を流して張る。
if [ "${1:-}" = run ]; then
  shift
  set -- run --no-auto-install "$@"
fi

# package.json のある階層（リポの最上位からの相対。最上位なら空）
pkg_dir=""
# lefthook が無いときに出す入れ方
install_hint="bun install"

resolve() {
  if command -v realpath >/dev/null 2>&1; then
    realpath "$1" 2>/dev/null || printf '%s\n' "$1"
  else
    printf '%s\n' "$1"
  fi
}

self=$(resolve "$0")
top=$(git rev-parse --show-toplevel) || exit 1
common=$(git rev-parse --path-format=absolute --git-common-dir) || exit 1
main=$(dirname "$common")
sub=${pkg_dir:+$pkg_dir/}

for cand in "$top/${sub}node_modules/.bin/lefthook" "$main/${sub}node_modules/.bin/lefthook"; do
  if [ -x "$cand" ]; then
    exec "$cand" "$@"
  fi
done

old_ifs=$IFS
IFS=:
for dir in $PATH; do
  IFS=$old_ifs
  cand="${dir:-.}/lefthook"
  if [ -f "$cand" ] && [ -x "$cand" ] && [ "$(resolve "$cand")" != "$self" ]; then
    exec "$cand" "$@"
  fi
done
IFS=$old_ifs

echo "lefthook が見つからないためコミットを止めました（scripts/lefthook.sh）。" >&2
echo "探した場所: $top/${sub}node_modules/.bin/lefthook、$main/${sub}node_modules/.bin/lefthook、PATH" >&2
echo "入れ方: ${main}${pkg_dir:+/$pkg_dir} で $install_hint を流す" >&2
exit 1
