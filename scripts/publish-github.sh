#!/usr/bin/env bash
# Publish LookJSON to GitHub (Andortk/LookJSON).
# Run ONLY when you are ready: ./scripts/publish-github.sh
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
REPO="Andortk/LookJSON"
VERSION="${1:-1.0.0}"
TAG="v${VERSION}"

cd "$ROOT"

if ! command -v gh >/dev/null; then
  echo "GitHub CLI (gh) is required." >&2
  exit 1
fi

if ! gh auth status >/dev/null 2>&1; then
  echo "Run: gh auth login" >&2
  exit 1
fi

echo "==> Running tests"
xcodebuild test \
  -project LookJSON.xcodeproj \
  -scheme LookJSONCoreTests \
  -destination 'platform=macOS,arch=arm64' \
  -quiet

if [[ ! -d .git ]]; then
  echo "==> Initializing git repository"
  git init
  git branch -M main
fi

echo "==> Staging files"
git add -A
if git diff --cached --quiet; then
  echo "No changes to commit."
else
  git commit -m "Release LookJSON ${VERSION}

Native macOS 26 JSON preview app for Apple Silicon.
- Side-by-side source and tree browser
- Liquid Glass UI
- Offline, MIT licensed"
fi

if ! git remote get-url origin >/dev/null 2>&1; then
  if gh repo view "$REPO" >/dev/null 2>&1; then
    echo "==> Linking existing remote $REPO"
    git remote add origin "https://github.com/${REPO}.git"
  else
    echo "==> Creating GitHub repository $REPO"
    gh repo create "$REPO" \
      --public \
      --description "Fast, beautiful JSON preview app for Apple Silicon Macs. Liquid Glass UI, side-by-side tree browser." \
      --source . \
      --remote origin \
      --push
  fi
fi

echo "==> Pushing main"
git push -u origin main

if [[ "${SKIP_RELEASE:-}" != "1" ]]; then
  echo "==> Building release DMG"
  ./scripts/build-dmg.sh "$VERSION"

  if ! git rev-parse "$TAG" >/dev/null 2>&1; then
    git tag -a "$TAG" -m "LookJSON ${VERSION}"
  fi

  echo "==> Pushing tag and creating GitHub release"
  git push origin "$TAG" 2>/dev/null || true

  if gh release view "$TAG" >/dev/null 2>&1; then
    gh release upload "$TAG" "LookJSON-${VERSION}-macOS-arm64.dmg" --clobber
  else
    gh release create "$TAG" \
      "LookJSON-${VERSION}-macOS-arm64.dmg" \
      --title "LookJSON ${VERSION}" \
      --notes "First public release of LookJSON for Apple Silicon (macOS 26+).

## Install
1. Download \`LookJSON-${VERSION}-macOS-arm64.dmg\`
2. Drag LookJSON to Applications
3. If needed: \`xattr -cr /Applications/LookJSON.app\`"
  fi
fi

echo ""
echo "Published: https://github.com/${REPO}"
echo "Done."