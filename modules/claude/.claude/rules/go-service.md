---
paths:
  - "**/*.go"
---

# Go 服務

**只在長駐的服務適用**(HTTP / gRPC API、worker、consumer:有 router、handler 或在 loop 裡等工作);指令列工具看 `go-cli.md`,忽略這份。這份是 `go.md` 的下一層,只放服務特有的。同一個 repo 同時有 CLI 和服務時,依入口層判斷:CLI 指令套用 `go-cli.md`,伺服器入口套用 `go-service.md`,兩者共用的 usecase 以下只看 `go.md`。

## 分層

- 由外往內是 Router → Controller / Adapter → Usecase → Repository → Domain。
- Controller / adapter 是入口層:綁定、驗證、呼叫一個 usecase method、對應結果或錯誤。
- Request DTO 和 response view 分開定義,只屬於入口層;repository 和 usecase 不 import DTO 或 view。

## 命名

- 入口層的檔名:`user_controller.go`、`user_dto.go`;package `dto`。
- Repository / adapter 的 constructor 回傳 interface(`go.md`);controller 照同樣的寫法。

## 錯誤

- 呼叫端看到的錯誤訊息由我們自己寫(`coding.md`):基礎設施的錯誤在發生處記下原因,回傳去敏感化的錯誤;資料庫、外部服務、驗證套件的原始訊息不出現在回應裡。
- 錯誤類型對應到傳輸層狀態碼(HTTP、gRPC)集中在一處;controller 不自己組狀態碼。

## Log

- 服務的事件和錯誤記在 `slog`(`go.md`),在處理錯誤的那一層記一次。

## 設定

- key 是 `UPPER_SNAKE`;環境變數一律覆蓋 `.env` 檔。

## HTTP

- JSON 用 camelCase;int64 ID 用 `json:"id,string"`;PATCH 的可選欄位用指標。
- 用標準狀態碼(404、400、409、429…);若 client 逼不得已要別的,在唯一的對應函式裡處理,並加註解寫明是哪個 client、什麼原因。
