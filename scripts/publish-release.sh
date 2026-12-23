#!/usr/bin/env bash
# 生成 Release 说明（含直链/加速下载表格）、创建本次构建的独立 Release，并清理过期 Release。
# 需要环境变量：
#   GITHUB_REPOSITORY / GITHUB_SHA / GITHUB_RUN_ID（Actions 内置）
#   GH_TOKEN（gh CLI 凭据）
#   TAG_PREFIX     例如 v25.12-Ultimate（每次构建 tag = TAG_PREFIX-YYYYMMDD-HHMM）
#   RELEASE_TITLE  例如 "ImmortalWrt @IMMORTALWRT_VERSION@ x86-64 · 全能版"（标题会替换版本占位符并追加「（内核 x.y.z）」）
#   NOTES_FILE     说明模板（支持 @IMMORTALWRT_VERSION@ / @IMMORTALWRT_SOURCE@ / @KERNEL_VERSION@ / @BUILD_TIME@ / @ARTIFACTS_URL@ 占位符）
#   ASSET_DIR      待发布产物所在目录（打包好的镜像与 packages tar.xz）
#   KERNEL_VERSION 内核完整版本，如 6.12.121
#   BUILD_TIME     北京时间戳 YYYYMMDD-HHMM
#   IMMORTALWRT_VERSION 上游最近正式版版本号，如 25.12.2（未设置时退回 25.12）
# 可选：IMMORTALWRT_AHEAD（相对该 tag 领先的提交数，默认 0）、IMMORTALWRT_COMMIT（源码短哈希）、
#       KEEP_COUNT（默认 3）、KEEP_DAYS（默认 3）、GEN_PROXY（默认 https://gh-proxy.com/）
set -euo pipefail

: "${GITHUB_REPOSITORY:?}" "${TAG_PREFIX:?}" "${BUILD_TIME:?}" "${KERNEL_VERSION:?}"
: "${RELEASE_TITLE:?}" "${NOTES_FILE:?}" "${ASSET_DIR:?}"

KEEP_COUNT="${KEEP_COUNT:-3}"
KEEP_DAYS="${KEEP_DAYS:-3}"
GEN_PROXY="${GEN_PROXY:-https://gh-proxy.com/}"
GEN_PROXY="${GEN_PROXY%/}/"
RELEASE_TAG="${TAG_PREFIX}-${BUILD_TIME}"
GITHUB_SHA="${GITHUB_SHA:-$(git rev-parse HEAD)}"

# ImmortalWrt 上游版本（由工作流从 openwrt-25.12 分支祖先 tag 解析）
IMMORTALWRT_VERSION="${IMMORTALWRT_VERSION:-25.12}"
IMMORTALWRT_AHEAD="${IMMORTALWRT_AHEAD:-0}"
IMMORTALWRT_COMMIT="${IMMORTALWRT_COMMIT:-${GITHUB_SHA:0:7}}"
if ! [[ "$IMMORTALWRT_AHEAD" =~ ^[0-9]+$ ]]; then
  echo "::warning::IMMORTALWRT_AHEAD 非数字（${IMMORTALWRT_AHEAD}），按 0 处理"
  IMMORTALWRT_AHEAD=0
fi
if [ "$IMMORTALWRT_AHEAD" -gt 0 ]; then
  IMMORTALWRT_SOURCE="v${IMMORTALWRT_VERSION}，领先 ${IMMORTALWRT_AHEAD} 个提交，源码 ${IMMORTALWRT_COMMIT}"
else
  IMMORTALWRT_SOURCE="v${IMMORTALWRT_VERSION}，源码 ${IMMORTALWRT_COMMIT}"
fi
RELEASE_TITLE="${RELEASE_TITLE//@IMMORTALWRT_VERSION@/$IMMORTALWRT_VERSION}"
ARTIFACTS_URL="${ARTIFACTS_URL:-https://github.com/${GITHUB_REPOSITORY}/actions/runs/${GITHUB_RUN_ID:-}}"
BASE_DL_URL="https://github.com/${GITHUB_REPOSITORY}/releases/download/${RELEASE_TAG}"
BUILD_TIME_HUMAN="${BUILD_TIME:0:4}-${BUILD_TIME:4:2}-${BUILD_TIME:6:2} ${BUILD_TIME:9:2}:${BUILD_TIME:11:2}"

BODY_FILE="release-body.md"
TMP_TSV="$(mktemp)"
TMP_TAGS="$(mktemp)"
trap 'rm -f "$TMP_TSV" "$TMP_TAGS" 2>/dev/null || true' EXIT

[ -d "$ASSET_DIR" ] || { echo "错误: 产物目录不存在: $ASSET_DIR"; exit 1; }
[ -f "$NOTES_FILE" ] || { echo "错误: 说明模板不存在: $NOTES_FILE"; exit 1; }

# 1. 生成 Release 正文：模板替换 + 下载表格
sed \
  -e "s|@IMMORTALWRT_VERSION@|${IMMORTALWRT_VERSION}|g" \
  -e "s|@IMMORTALWRT_SOURCE@|${IMMORTALWRT_SOURCE}|g" \
  -e "s|@KERNEL_VERSION@|${KERNEL_VERSION}|g" \
  -e "s|@BUILD_TIME@|${BUILD_TIME_HUMAN}|g" \
  -e "s|@ARTIFACTS_URL@|${ARTIFACTS_URL}|g" \
  "$NOTES_FILE" > "$BODY_FILE"

{
  printf '\n## 下载\n\n'
  printf '| 类别 | 文件 | 直链 | 加速 |\n'
  printf '| :--- | :--- | :--- | :--- |\n'
} >> "$BODY_FILE"

add_row() {
  local label="$1" file="$2"
  local url="${BASE_DL_URL}/${file// /%20}"
  printf '| %s | `%s` | [下载](%s) | [加速](%s%s) |\n' \
    "$label" "$file" "$url" "$GEN_PROXY" "$url" >> "$BODY_FILE"
}

shopt -s nullglob
assets=()
for file in "$ASSET_DIR"/*.img.gz "$ASSET_DIR"/packages-*.tar.xz; do
  assets+=("$file")
done
shopt -u nullglob
[ "${#assets[@]}" -gt 0 ] || { echo "错误: $ASSET_DIR 下没有可发布的产物"; exit 1; }

for file in "$ASSET_DIR"/*-squashfs-combined.img.gz; do add_row "传统 BIOS · squashfs" "$(basename "$file")"; done
for file in "$ASSET_DIR"/*-ext4-combined.img.gz; do add_row "传统 BIOS · ext4" "$(basename "$file")"; done
for file in "$ASSET_DIR"/*-squashfs-combined-efi.img.gz; do add_row "UEFI · squashfs" "$(basename "$file")"; done
for file in "$ASSET_DIR"/*-ext4-combined-efi.img.gz; do add_row "UEFI · ext4" "$(basename "$file")"; done
for file in "$ASSET_DIR"/packages-*.tar.xz; do add_row "软件源" "$(basename "$file")"; done

if ! ls "$ASSET_DIR"/*-combined.img.gz >/dev/null 2>&1; then
  echo "::warning::未找到传统 BIOS 镜像 (*-combined.img.gz)，本次仅发布 UEFI 镜像"
fi

echo "===== Release 正文 ($BODY_FILE) ====="
cat "$BODY_FILE"

# 2. 创建独立 Release（tag = TAG_PREFIX-YYYYMMDD-HHMM）
gh release create "$RELEASE_TAG" "${assets[@]}" \
  --target "$GITHUB_SHA" \
  --title "🚀 ${RELEASE_TITLE}（内核 ${KERNEL_VERSION}）" \
  --notes-file "$BODY_FILE"
echo "已发布 Release: ${RELEASE_TAG}"

# 3. 清理：只保留最近 KEEP_COUNT 个、且不超过 KEEP_DAYS 天的新式 Release；
#    同时删除旧方案遗留的固定 tag（$TAG_PREFIX）。
now_epoch="$(TZ=Asia/Shanghai date +%s)"
delete_tags=""
: > "$TMP_TAGS"

gh api --paginate "repos/${GITHUB_REPOSITORY}/releases?per_page=100" \
  --jq '.[] | [.tag_name, (.draft | tostring)] | @tsv' > "$TMP_TSV" || {
    echo "::warning::读取历史 Release 列表失败，跳过清理（本次发布不受影响）"
    exit 0
  }

while IFS=$'\t' read -r tag draft; do
  [ -n "${tag:-}" ] || continue
  [ "$draft" = "true" ] && continue

  if [ "$tag" = "$TAG_PREFIX" ]; then
    delete_tags+="${tag}"$'\n'          # 旧方案固定 tag
    continue
  fi

  case "$tag" in
    "${TAG_PREFIX}"-[0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9]-[0-9][0-9][0-9][0-9]) ;;
    *) continue ;;                      # 其它 tag（含另一变体）不碰
  esac

  suffix="${tag#"${TAG_PREFIX}"-}"
  epoch="$(TZ=Asia/Shanghai date -d "${suffix:0:4}-${suffix:4:2}-${suffix:6:2} ${suffix:9:2}:${suffix:11:2}:00" +%s 2>/dev/null || true)"
  [ -n "$epoch" ] || continue
  printf '%s\t%s\n' "$epoch" "$tag" >> "$TMP_TAGS"
done < "$TMP_TSV"

idx=0
while IFS=$'\t' read -r epoch tag; do
  [ -n "${tag:-}" ] || continue
  age=$(( now_epoch - epoch ))
  if [ "$tag" = "$RELEASE_TAG" ] || { [ "$idx" -lt "$KEEP_COUNT" ] && [ "$age" -le $(( KEEP_DAYS * 86400 )) ]; }; then
    echo "保留: ${tag}（已有 $(( age / 3600 )) 小时）"
    idx=$(( idx + 1 ))
  else
    echo "待删: ${tag}（已有 $(( age / 3600 )) 小时）"
    delete_tags+="${tag}"$'\n'
  fi
done < <(sort -rn "$TMP_TAGS")

while IFS= read -r tag; do
  [ -n "${tag:-}" ] || continue
  echo "删除历史 Release: ${tag}"
  gh release delete "$tag" --yes --cleanup-tag || echo "::warning::删除 Release 失败: ${tag}"
done <<< "$delete_tags"
