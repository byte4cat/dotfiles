---
paths:
  - "**/*.go"
---

# Go 指令列工具

**只在指令列工具適用**(執行一次就結束,由人或 agent 在終端機呼叫);長駐的服務看 `go-service.md`,忽略這份。這份是 `go.md` 的下一層,只放 CLI 特有的。同一個 repo 同時有 CLI 和服務時,依入口層判斷:CLI 指令套用 `go-cli.md`,伺服器入口套用 `go-service.md`,兩者共用的 usecase 以下只看 `go.md`。

## 分層與組裝

- 入口層是指令(cobra 的 `RunE`,或專案自己的子指令分派),放在 `cmd/`,一個指令或一組相關指令一個檔(`task_cmd.go`)。`cmd/` 底下可以沿用 cobra 的慣例檔名(`root.go`),不必照 `go.md` 的 `<package>.go`。
- 指令樹由函式建立(`newRootCmd(deps)`),不用 `init()` 註冊指令,也不用 package 層級的 `rootCmd`(`go.md`:不用可變的 package 層級變數)。
- 對外世界從一個 `Deps` 傳進去:stdin / stdout / stderr、`Getenv`、`Getwd`、`Now`,以及開資料庫之類的資源。`main` 只負責組裝,然後呼叫 `Run(ctx, args, deps) int` 拿到 exit code。
- 需要延遲開啟的資源(資料庫):repository、usecase 的組裝也寫在 `main`,包成 `Deps.Open(ctx) (Services, error)` 這類函式傳進去;`cmd` 只在需要時呼叫它,不自己組裝。
- 互動的部分(開編輯器、確認提示)當成 adapter:介面放 `domain/`,由 usecase 呼叫,測試換成 fake,整段流程才測得到。
- 資料庫、網路這類資源在指令真的需要時才開啟,`--help`、補全不應該建立任何檔案。

## 輸出

- 給人看的結果寫 stdout;錯誤、警告、提示寫 stderr。這些是輸出,不是 log,不用 `slog`;只有 `--verbose` 之類的診斷訊息才用 `slog` 寫到 stderr。
- 給程式和 agent 用的輸出加 `--json`:欄位 camelCase,用穩定的 id(不用會變動的序號)。`--json` 的欄位是對外契約,只增不改(`coding.md`)。
- 印到 stdout / stderr 的 `fmt.Fprint*` 不逐行處理錯誤;在 `.golangci.yml` 開 `linters.exclusions.presets: [std-error-handling]`,不要每行加 `_ =`。寫檔案仍要檢查錯誤。

## 錯誤

- 錯誤一路往上回傳,由最外層印一次(`prog: <錯誤>`)並回傳非零 exit code;指令裡不自己印錯誤再回傳。
- 這是本機工具,使用者需要知道原因:錯誤鏈可以帶著底層原因(SQLite、git 的訊息),`coding.md` 的「原始訊息不能出現」只管對外服務的回應,不管本機工具。密碼、token 仍然不能印(例如 URL 裡的帳密要先拿掉)。
- Exit code:成功 0,失敗 1;參數錯誤由 CLI 套件處理即可。

## 設定與檔案

- 設定來源的優先順序:flag > 環境變數 > 預設值;環境變數用工具名稱當前綴(`NDO_DB`)。
- 資料檔遵守 XDG(`$XDG_DATA_HOME`,預設 `~/.local/share/<工具>/`);設定檔用 `$XDG_CONFIG_HOME`。相對路徑的 XDG 變數無效,要忽略。

## 測試

- 指令層用 `Run` 搭配假的 `Deps` 測:輸入參數,檢查 exit code、stdout、stderr。
- 測試會呼叫真的外部工具時,把它和使用者的設定隔開(例如 git 設 `GIT_CONFIG_GLOBAL` 指到暫存檔,避免讀到簽章、hooks)。
