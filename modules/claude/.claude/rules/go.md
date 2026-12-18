---
paths:
  - "**/*.go"
---

# Go 程式碼

共用規則(順著既有模式、固定值、時間、註解、測試)在 `coding.md`;這裡放不分專案類型、Go 特有的。依專案類型再加一層:

- **`go-service.md`**:長駐的服務(HTTP / gRPC API、worker、consumer)。
- **`go-cli.md`**:執行一次就結束的指令列工具(由人或 agent 在終端機呼叫)。

下一層和這份衝突時,以下一層為準。同一個 repo 同時有 CLI 和服務時,依入口層判斷:CLI 指令套用 `go-cli.md`,伺服器入口套用 `go-service.md`,兩者共用的 usecase 以下只看 `go.md`。專案專屬的(錯誤套件、tracing、路由、測試環境)在各專案的 `.claude/rules/`。

## 分層

- 由外往內是:入口層(服務的 controller / adapter、CLI 的指令)→ Usecase → Repository → Domain,依賴只能往內指:`domain` 不 import 其他層,repository 和 usecase 不 import 入口層的型別。usecase 需要的資料形狀宣告在 `domain`;入口層負責把輸入轉進去、把結果轉成輸出。
- 入口層只做綁定、驗證、呼叫一個 usecase method、把結果或錯誤轉成輸出;不放商業邏輯。各類專案的入口層長什麼樣子,見下一層的規則。
- 由外層實作、給 usecase 用的介面一律放在 `domain/`:repository、Transactor、備份之類的資料庫能力、外部系統和外部程式(git、編輯器)的 adapter。實作是小寫開頭的 struct(`userRepository`),constructor 回傳 interface。
- Usecase 的 constructor 回傳具體型別;有第二個實作時才抽 interface(`coding.md`:不要預先抽象)。
- 沒有資料庫和外部系統的小工具(單一檔案、一兩個指令)可以不分層,需要時再拆(`coding.md`:不要預先抽象)。
- 依賴在同一處(`main` 或啟動流程)手動組裝;不用 DI 框架,不用 package 層級的依賴。
- Transaction 由 usecase 開,repository 從 context 取得 transaction,自己不開。
- 會影響行程外部的副作用(publish、通知、寄信)在 transaction commit 之後才做,不放在 transaction 裡;它們的錯誤要處理,不能丟掉。

## 命名

- 檔名是 `<entity>_<layer>.go`(`user_usecase.go`、`user_repo.go`);package 共用的程式碼放 `<package>.go`。入口層的檔名見下一層。
- Package 名稱短、小寫、單數(`usecase`、`repository`);import alias 只用來解決名稱衝突。
- Constructor 叫 `NewXxx`,依賴一行一個。
- Receiver 用型別的簡短縮寫(`u`、`uc`、`d`),同一型別的所有 method 都一樣。
- 時間相關的常數或設定在名稱標出單位(`*Timeout time.Duration`、`*Secs int`)。

## 錯誤

- 預期中的商業錯誤用 sentinel 或專案的錯誤型別;基礎設施的錯誤在發生處包一次,寫明在做什麼、對象是誰。
- Repository 把「找不到」轉成專案的 not-found 錯誤;usecase 用 `errors.Is` 換成領域錯誤。不要比對錯誤字串。
- 自訂錯誤型別要實作 `Unwrap()`,讓 `errors.Is` / `errors.As` 看得到原因。
- 包錯誤用 `fmt.Errorf("decode header: %w", err)`,一定用 `%w`;錯誤字串小寫開頭、結尾不加標點。
- 一個錯誤要嘛回傳、要嘛處理(記 log、印給使用者),不要兩者都做;不要無註解的 `_ =`。
- `main` 和啟動流程以外不用 `panic`、`os.Exit`;library 回傳錯誤。對 context value 做型別斷言要用兩個回傳值的寫法。
- 錯誤最後給誰看、能包含多少底層細節,見下一層。

## 型別與 API

- 零值要能用,或者 constructor 是唯一的建立方式;不要讓呼叫端拿到半初始化的物件。
- 不用 `init()` 做有副作用的事,不用可變的 package 層級變數;需要的東西從 constructor 傳進去。
- 已知型別時不用 `any`;泛型只在真的有多種型別共用同一段邏輯時用。
- 含 mutex 的 struct 不複製,傳指標。
- Enum(`coding.md`:一組相關的固定值)在 Go 的寫法是具名型別加上該型別的 `const` 區塊,常數命名 `Type_Value`,讓作用域從名稱就看得出來:

  ```go
  // Status is whether a task is done.
  type Status string

  const (
      // Status_Pending is a task still to do.
      Status_Pending Status = "pending"
      Status_Done    Status = "done"
  )
  ```

  - 只在程式內部用的,底層用 `int` 搭配 `iota`;會存進資料庫、輸出成 JSON 或從外部讀入的,底層用 `string`,值就是存起來的字。
  - 不用沒有型別的 `const` 群組,也不用幾個互斥的 bool 表示狀態;函式回傳多種結果時回傳 enum,不回傳多個 bool。
  - 需要時在型別旁加 `String()`、`IsValid()`、`ParseXxx(s) (Xxx, error)`(未知值回傳錯誤);用 `switch` 實作,不用 package 層級的 map。
- 對自己的 enum 做 `switch` 時列出每個值,`default` 回傳錯誤,不默默略過未知值。`.golangci.yml` 開 `exhaustive` linter,新增值時 lint 會指出每個要補的 `switch`。
- 匯出的識別字要有以名稱開頭的 doc comment(`// FindUser returns ...`)。

## Context

- 會做 I/O 或可能阻塞的函式,第一個參數是 `ctx context.Context`。
- 從呼叫端的 `ctx` 衍生;`context.Background()` 只用在 `main`、啟動流程和測試。必須比呼叫端活得久的工作,給它自己的 timeout context,刻意啟動,不要丟出去就不管。
- 函式用 named `err` 給 `defer` 讀(例如記到 span)時,之後一律用 `=` 指定;在內層區塊寫 `x, err := ...` 會遮蔽它。

## Log

- 要記 log 時只用 `log/slog`,用 key-value:`slog.Warn("failed to refresh cache", "key", key, "err", err)`。錯誤的 key 一律是 `"err"`。
- 在處理錯誤的地方記一次 log,不要每層都記。
- 什麼時候該記 log、什麼時候是給使用者的輸出,見下一層。

## 資源

- 開了就關:`defer rows.Close()`、`defer resp.Body.Close()`、`defer cancel()`,緊接在檢查錯誤之後。
- 寫入用的 `Close()` / `Flush()` 要檢查錯誤,不要只 `defer` 了事。
- HTTP client 一定設 timeout,對外呼叫不用 `http.DefaultClient`。
- 執行外部程式用 `exec.CommandContext` 並設 timeout(等人操作的互動程式除外,例如編輯器);參數一個一個傳,不經過 shell。

## 資料庫 migration

- 一律用 [golang-migrate](https://github.com/golang-migrate/migrate)(`github.com/golang-migrate/migrate/v4`),不自己寫 migration 機制。
- 用工具建立檔案:`migrate create -ext sql -dir <目錄> <描述>`,檔名前綴是它產生的 UTC 時間戳(`20261217145851_<描述>.up.sql` / `.down.sql`);不加 `-seq`,也不手寫檔名。專案有任務入口時包一層(`make migration name=<描述>`)。用 `embed` 加 `source/iofs` 帶進執行檔。已套用的不改,要變更就加新的(`coding.md`)。
- 會有多個程序同時跑 migration 時(CLI 每次執行都跑、服務有多個副本),確認 driver 的鎖能跨程序:Postgres、MySQL 的 driver 用 advisory lock 可以;SQLite 的只鎖同一個程序,要另外加檔案鎖(flock),並寫一個同時開新資料庫的測試。
- 用 `WithInstance` 傳入自己的 `*sql.DB` 時,不要呼叫 `m.Close()`:driver 的 `Close` 會把這個連線一起關掉。

## 設定

- 設定是一個在啟動時載入、往下傳遞的 struct;無法解析的值要讓啟動失敗。
- 機密不放進 repo、不嵌進執行檔;從環境變數或掛載的檔案取得。
- 來源和優先順序見下一層。

## 並行

- 每個 goroutine 都要有人等它結束:讀結果前先 `sync.WaitGroup` + `wg.Wait()`;想要第一個錯誤就取消其他的,用 `errgroup.WithContext`。
- 長時間執行的迴圈要 select `ctx.Done()`;共用狀態用 mutex 保護或用 channel 傳遞,寫入者還可能在跑時不要讀。
- Closure 要捕捉對的變數:用該次迴圈的變數,不要誤用外層的。

## 註解

- Interface method 上方用一句短註解說明它做什麼、有什麼規則(`// only admins can delete users`);實作保留 `// X implements domain.Y.` 那行。

## Import 與格式

- 每次修改都跑 `gofmt -s`;`go vet`、`golangci-lint`(v2)沒有警告。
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
