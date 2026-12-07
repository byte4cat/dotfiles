---
paths:
  - "**/*.sh"
  - "**/*.bash"
  - "**/*.zsh"
  - "**/.zshrc"
  - "**/.bashrc"
  - "**/bin/*"
---

# Shell 腳本

共用規則在 `coding.md`;這裡只放 shell 特有的。

## 開頭

- 第一行寫明直譯器:`#!/usr/bin/env bash`(或 `zsh`);用 bash 語法就不要宣稱是 `sh`。要跑在 POSIX `sh` 的腳本只用 POSIX 語法。
- Bash 腳本開頭 `set -euo pipefail`;刻意允許失敗的指令寫 `cmd || true` 並註解原因。
- 腳本要能從任何目錄執行:需要自己的位置時用 `"$(dirname "$(realpath "$0")")"`,不假設目前目錄。

## 變數與引號

- 變數一律加雙引號:`"$var"`、`"${arr[@]}"`;不加引號只在刻意要分割時,並註解。
- 函式裡的變數用 `local`;常數用大寫並 `readonly`。
- 指令替換用 `$(...)`,不用反引號。
- 條件判斷用 `[[ ... ]]`(bash / zsh);數字比較用 `(( ... ))`。
- 必要的變數用 `"${VAR:?VAR is required}"` 檢查,不讓空值往下跑。

## 安全

- 刪除或覆蓋前確認路徑不是空的:`rm -rf "${dir:?}/"*`,不寫 `rm -rf "$dir/"*`。
- 不用 `eval`,不把外部輸入當指令執行。
- 暫存檔用 `mktemp`,並 `trap 'rm -rf "$tmp"' EXIT` 清掉。
- 秘密不寫在腳本裡,也不用 `set -x` 印出含秘密的指令。
- 會改動系統或家目錄的腳本,先檢查前提(OS、必要的指令存在)再動手,失敗時說清楚為什麼。

## 寫法

- 檢查指令是否存在用 `command -v foo >/dev/null`,不用 `which`。
- 讀檔逐行用 `while IFS= read -r line; do ...; done < file`;檔名可能有空白時用 `find -print0` + `read -d ''` 或 `xargs -0`。
- 不 parse `ls` 的輸出;用 glob 或 `find`。
- 錯誤訊息印到 stderr(`>&2`),結束時給非零的 exit code。
- 背景或桌面觸發的腳本,log 寫進 systemd journal(`logger -t <腳本名>`),不自己寫 log 檔;專案已有共用的 log 函式就用它。除錯用的詳細訊息只在 `DEBUG=1` 時記錄。
- 超過幾十行、需要資料結構或複雜邏輯時,改用 Python 等語言寫。
- 重複的步驟寫成函式;腳本主流程放在 `main "$@"` 裡,檔案最後才呼叫。

## 檢查

- 改完用 `shellcheck` 檢查(zsh 不支援,改用 `zsh -n` 檢查語法);`# shellcheck disable=SCxxxx` 要寫原因。
- 格式照專案設定(`shfmt` 等)。
