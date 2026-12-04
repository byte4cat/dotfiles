---
paths:
  - "**/*.go"
---

# Go 程式碼

共用規則(順著既有模式、固定值、時間、註解、測試)在 `coding.md`;這裡只放 Go 特有、不分專案的。專案專屬的(錯誤套件、tracing、路由、測試環境)在各專案的 `.claude/rules/`。

## 分層

- 分層是 Router → Controller / Adapter → Usecase → Repository → Domain,依賴只能往內指:`domain` 不 import 其他層,repository 和 usecase 不 import DTO 或 view。usecase 需要的資料形狀宣告在 `domain`;controller 負責把 DTO 轉進去、把結果轉成 view。
- Repository 的 interface 放在 `domain/`;實作是小寫開頭的 struct(`userRepository`),constructor 回傳 interface。
- 依賴在同一處(啟動或 route setup)手動組裝;不用 DI 框架,不用 package 層級的依賴。
- Controller / adapter 只做綁定、驗證、呼叫一個 usecase method、對應結果或錯誤;不放商業邏輯。
- Transaction 由 usecase 開,repository 從 context 取得 transaction,自己不開。
- 會影響行程外部的副作用(publish、通知、寄信)在 transaction commit 之後才做,不放在 transaction 裡;它們的錯誤要處理,不能丟掉。

## 命名

- 檔名是 `<entity>_<layer>.go`(`user_usecase.go`、`user_repo.go`、`user_controller.go`、`user_dto.go`);package 共用的程式碼放 `<package>.go`。
- Package 名稱短、小寫、單數(`usecase`、`repository`、`dto`);import alias 只用來解決名稱衝突。
- Constructor 叫 `NewXxx`,依賴一行一個,回傳 interface。
- Receiver 用型別的簡短縮寫(`u`、`uc`、`d`),同一型別的所有 method 都一樣。
- 時間相關的常數或設定在名稱標出單位(`*Timeout time.Duration`、`*Secs int`)。

## 錯誤

- 預期中的商業錯誤用 sentinel 或專案的錯誤型別;基礎設施的錯誤在發生處包一次,記下原因、回傳去敏感化的錯誤。
- Repository 把「找不到」轉成專案的 not-found 錯誤;usecase 用 `errors.Is` 換成領域錯誤。不要比對錯誤字串。
- 自訂錯誤型別要實作 `Unwrap()`,讓 `errors.Is` / `errors.As` 看得到原因。
- 錯誤類型對應到傳輸層狀態碼(HTTP、gRPC)集中在一處;controller 不自己組狀態碼。
- 包錯誤用 `fmt.Errorf("decode header: %w", err)`,一定用 `%w`;錯誤字串小寫開頭、結尾不加標點。
- 一個錯誤要嘛回傳、要嘛記 log 後處理,不要兩者都做;不要無註解的 `_ =`。
- `main` 和啟動流程以外不用 `panic`、`os.Exit`;library 回傳錯誤。對 context value 做型別斷言要用兩個回傳值的寫法。

## 型別與 API

- 零值要能用,或者 constructor 是唯一的建立方式;不要讓呼叫端拿到半初始化的物件。
- 不用 `init()` 做有副作用的事,不用可變的 package 層級變數;需要的東西從 constructor 傳進去。
- 已知型別時不用 `any`;泛型只在真的有多種型別共用同一段邏輯時用。
- 含 mutex 的 struct 不複製,傳指標。
- 對自己的 enum 做 `switch` 時列出每個值,`default` 回傳錯誤,不默默略過未知值。
- 匯出的識別字要有以名稱開頭的 doc comment(`// FindUser returns ...`)。

## Context

- 會做 I/O 或可能阻塞的函式,第一個參數是 `ctx context.Context`。
- 請求流程裡從請求的 `ctx` 衍生;`context.Background()` 只用在 `main`、啟動流程和測試。必須比請求活得久的工作,給它自己的 timeout context,刻意啟動,不要丟出去就不管。
- 函式用 named `err` 給 `defer` 讀(例如記到 span)時,之後一律用 `=` 指定;在內層區塊寫 `x, err := ...` 會遮蔽它。

## Log

- 只用 `log/slog`,用 key-value:`slog.Warn("failed to refresh cache", "key", key, "err", err)`。錯誤的 key 一律是 `"err"`。
- 在處理錯誤的地方記一次 log,不要每層都記。

## 資源

- 開了就關:`defer rows.Close()`、`defer resp.Body.Close()`、`defer cancel()`,緊接在檢查錯誤之後。
- 寫入用的 `Close()` / `Flush()` 要檢查錯誤,不要只 `defer` 了事。
- HTTP client 一定設 timeout,對外呼叫不用 `http.DefaultClient`。

## 設定

- 設定是一個在啟動時載入、往下傳遞的 struct;key 是 `UPPER_SNAKE`。環境變數一律覆蓋 `.env` 檔,無法解析的值要讓啟動失敗。
- 機密不放進 repo、不嵌進執行檔;從環境變數或掛載的檔案取得。

## HTTP

- JSON 用 camelCase;int64 ID 用 `json:"id,string"`;PATCH 的可選欄位用指標。
- Request DTO 和 response view 分開定義。
- 用標準狀態碼(404、400、409、429…);若 client 逼不得已要別的,在唯一的對應函式裡處理,並加註解寫明是哪個 client、什麼原因。

## 並行

- 每個 goroutine 都要有人等它結束:讀結果前先 `sync.WaitGroup` + `wg.Wait()`;想要第一個錯誤就取消其他的,用 `errgroup.WithContext`。
- 長時間執行的迴圈要 select `ctx.Done()`;共用狀態用 mutex 保護或用 channel 傳遞,寫入者還可能在跑時不要讀。
- Closure 要捕捉對的變數:用該次迴圈的變數,不要誤用外層的。

## 註解

- Interface method 上方用一句短註解說明它做什麼、有什麼規則(`// only admins can delete users`);實作保留 `// X implements domain.Y.` 那行。

## Import 與格式

- 每次修改都跑 `gofmt -s`;`go vet`、`golangci-lint` 沒有警告。
- Import 分三組,中間空一行:標準函式庫、第三方、本 module。

## 測試

- 測試用表格驅動:

  ```go
  testCases := []struct {
      Name     string
      Input    ...
      Expected ...
  }{...}
  for i, tc := range testCases {
      t.Run(fmt.Sprintf("CASE %d: %s", i+1, tc.Name), func(t *testing.T) { ... })
  }
  ```

- 測試函式命名 `TestType_Method`。
- `testify`:後面步驟依賴的前置檢查用 `require`,一般檢查用 `assert`;比較錯誤用 `assert.ErrorIs`,不要用 `assert.Equal`。
- Helper 開頭呼叫 `t.Helper()`;清理用 `t.Cleanup`,不靠測試結尾的程式碼。
- 有並行的程式碼要用 `go test -race` 跑過。
