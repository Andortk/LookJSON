<div align="center">
  <img src="./assets/lookjson-logo-200.png" alt="LookJSON" width="200">

  <h1>LookJSON</h1>
  <p><strong>A fast, beautiful JSON preview app for Apple Silicon Macs</strong></p>

  <p>
    <img src="https://img.shields.io/badge/macOS-26%2B-blue?style=flat-square&logo=apple" alt="macOS 26+"/>
    <img src="https://img.shields.io/badge/Apple%20Silicon-arm64-blue?style=flat-square&logo=apple" alt="Apple Silicon"/>
    <img src="https://img.shields.io/badge/Swift-6-F05138?style=flat-square&logo=swift&logoColor=white" alt="Swift"/>
    <img src="https://img.shields.io/badge/SwiftUI-blue?style=flat-square&logo=swift&logoColor=white" alt="SwiftUI"/>
    <img src="https://img.shields.io/badge/License-MIT-green?style=flat-square" alt="MIT License"/>
  </p>

  <p>
    <a href="https://github.com/Andortk/LookJSON/stargazers">
      <img src="https://img.shields.io/github/stars/Andortk/LookJSON?style=flat-square&logo=github" alt="GitHub Stars"/>
    </a>
    <a href="https://github.com/Andortk/LookJSON/releases/latest">
      <img src="https://img.shields.io/github/v/release/Andortk/LookJSON?style=flat-square&logo=github" alt="Latest Release"/>
    </a>
  </p>
</div>

<br>

<p align="center">
  Double-click any <code>.json</code> file in Finder and instantly preview it — syntax-highlighted source on the left, an interactive tree on the right. Built for <b>macOS 26 Tahoe</b> with native <b>Liquid Glass</b> styling.
</p>

<br>

---

## ⚡️ Download

<a href="https://github.com/Andortk/LookJSON/releases/latest">
  <img height="60" alt="Download LookJSON" src="https://img.shields.io/badge/Download-Latest%20Release-blue?style=for-the-badge&logo=apple"/>
</a>

> Download the latest `LookJSON-*-macOS-arm64.dmg` from the [Releases](https://github.com/Andortk/LookJSON/releases) page.

### Install

1. Open the disk image — drag **LookJSON** into **Applications**
2. Eject the disk image and launch from Applications
3. If macOS blocks the app (unsigned build), remove quarantine once:

```bash
xattr -cr /Applications/LookJSON.app
```

---

## 💡 Why LookJSON?

| Without LookJSON | With LookJSON |
|:---:|:---:|
| ❌ Raw JSON in TextEdit | ✅ Syntax-highlighted source + tree browser |
| ❌ Manual formatting | ✅ One-click beautify / minify |
| ❌ Hunting through nested keys | ✅ Expand, collapse, and navigate visually |
| ❌ Slow, heavy JSON tools | ✅ Lightweight preview — opens fast, stays offline |

**Perfect for:**
- 👨‍💻 **Developers** — Inspect API responses and config files
- 📊 **Analysts** — Browse large JSON exports quickly
- 🔧 **DevOps** — Validate and explore deployment manifests

---

## ✨ Features

- **Instant preview** — raw text renders before background parsing completes
- **Side-by-side view** — source editor + interactive tree browser
- **Beautify & minify** — on-demand display formatting
- **Smart tree navigation** — expand/collapse all, per-level, click-to-expand rows
- **Value display modes** — truncated, click-to-view, or full value
- **Error highlighting** — invalid JSON markers with line and column
- **Default `.json` handler** — onboarding to set LookJSON as your JSON viewer
- **Private & offline** — no network, no tracking

---

## 📋 Requirements

- macOS 26 (Tahoe) or later
- Apple Silicon (arm64)

---

## 🛠 Build from source

```bash
git clone https://github.com/Andortk/LookJSON.git
cd LookJSON
xcodegen generate
xcodebuild -scheme LookJSON -destination 'platform=macOS,arch=arm64' build
```

### Run tests

```bash
swift test --package-path LookJSONCore
# or
xcodebuild test -scheme LookJSONCoreTests -destination 'platform=macOS,arch=arm64'
```

### Build a release DMG

```bash
./scripts/build-dmg.sh 1.0.0
```

---

## 📊 Performance

| Scenario | Target |
|---|---|
| 1 MB file — first text frame | < 200 ms |
| 1 MB file — parse + tree root | < 500 ms |
| App bundle size | < 8 MB |

Benchmarks are enforced in `LookJSONCoreTests`.

---

## 📄 License

MIT — see [LICENSE](LICENSE).

---

**Support the project** ☕

If you find LookJSON useful, consider supporting development with a small donation.

[Buy me a coffee](https://buymeacoffee.com/andortk)

---

<div align="center">
  <p>
    Made by <a href="https://github.com/Andortk">@Andortk</a>
  </p>
</div>