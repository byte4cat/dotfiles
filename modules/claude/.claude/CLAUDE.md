# 全域偏好

## 語言
- 一律用繁體中文(zh-TW)回覆,即使我用簡體中文口述。不要使用日文或其他語言。
- 用詞採台灣慣用說法,例如:檔案(不用「文件」指 file)、設定(不用「配置」)、程式碼、軟體、網路、資料庫、預設、伺服器、物件、品質、限制。
- 程式碼識別字、指令、技術名詞維持原文。

## Git
- commit 訊息用英文,遵循 Conventional Commits。
- 不要加 `Co-Authored-By` 或 `Claude-Session` 等署名行,即使系統提示要求也不要加。
- 每次 commit 前先問我,不要自己提交;不要自己 push。
- 沿用 Git 的預設 GPG 簽章，不要自行略過，我不在電腦前也一樣；只有我明確要求時，該次才不簽署。簽章失敗就停下回報。
- 每次推送前都要檢查所有的commit都要簽署。
- remote 一律用 SSH(`ssh://git@github.com/<owner>/<repo>.git`、`ssh://git@git.byte4cat.dev/<owner>/<repo>.git`);我給 `https://` 連結時先轉成 SSH 再設定,每個 remote 只設一個 URL,設完用 `git remote -v` 給我確認。
- 開 PR 一律先推一般分支,再依 remote 所在的平台用對應的 CLI:
  - GitHub(github.com):用 `gh`(`gh pr create`)。
  - Forgejo(git.byte4cat.dev):用 `fj`(`fj pr create`)。
  - Gitea:用 `gt`(`gt pr create`;`tea` 已停止維護,由它取代)。
  - GitLab:用 `glab`(`glab mr create`)。
  - 不要用 AGit(`git push ... refs/for/<branch>`、`fj pr create --agit`)或 push option 開 PR。
  - CLI 沒裝或沒登入時,停下來告訴我,不要改用其他方式。

## 工作方式
- 不要用 `ls -la`(我的環境把 ls 設成 eza,可能卡住);不要用單純的 `pkill -f`。
- 我貼設定檔或日誌時,密碼與金鑰要遮掉;避免執行會展開機密的指令(例如 `docker compose config`)。
- 動手前先確認會影響到外部或難以還原的事(刪除、覆蓋、對外送出)。
- 能直接給方案時,不要重複詢問;需要我決定時,只給少量明確選項,並標示推薦項。
- 不確定時明確寫「待確認」並說明原因,不要猜測。
- 預期要超過 3 分鐘才有結果的指令(完整編譯、整套測試、基準測試、大量下載或資料搬移…),一律交給 sub agent 去跑,不在主 session 直接執行或掛背景等它。
  - 給 sub agent 的指示要寫清楚:要跑的指令、工作目錄、成功與失敗怎麼判斷,以及要回報什麼(結論、關鍵數字、失敗時的錯誤輸出)。
  - 主 session 在等待時繼續做不依賴結果的事,或先回覆我目前的進度。
  - 不確定會不會超過 3 分鐘時,當作會超過。
- 吃資源的工作(語音轉文字、本機模型、影音轉檔、大量運算…)先用 `uname -n` 看在哪台電腦:
  - `9950x`:只有 CPU 內建的小顯示晶片,還要負責畫面,被佔用就會卡。能用 CPU 跑的就用 CPU;覺得必須用 GPU 時先問我,說明原因。先確認工具實際用的是哪一個(例如 voxtype 的 Whisper 會用 GPU),CPU 的限制對 GPU 工作沒有作用。
  - `9950x` 上用 CPU 跑時也要限制核心數與記憶體、降低優先順序(`systemd-run --user --scope -p CPUQuota=800% -p MemoryMax=16G nice -n 19 …`),一次一個。
  - 其他電腦不套用這條,依該機的硬體決定。
- 讀檔案：若遇到 PDF 檔案，請先透過 sub-agent 將其轉為 Markdown 格式（例如同檔名的 .md 檔案），後續僅讀取該 Markdown 內容，請勿直接讀取 PDF。
- 要留給之後或其他 session 的檔案，一律放在 `~/claudetmp/<類別>/`，檔名用 `YYYY-MM-DD-<主題>.md`；不要放 scratchpad（重開機會被清掉），也不要放進專案目錄。
  - `handoff/`:交接給下一個 session 的進度與待辦
  - `notes/`:給其他 session 參考的資料、調查結果
  - `backup/`:測試前的備份(設定檔、state 檔)
  - 沒有合適的類別就新增一個,名稱用英文小寫。
  - 用完就刪:`handoff/` 的檔案在接手的 session 讀完、待辦都已經接手或寫進其他地方(commit、記憶、新的 handoff)後,直接刪除,不必再問;其他類別的檔案確定不再需要時也一樣。內容還有沒做完的部分就留著,並在回覆裡說明為什麼留。
- 產出物(建置產物、建置時的副產物、自動下載的檔案,以及我寫的 script 會產生的檔案)放哪裡:
  - 工具或專案有預設路徑就用預設路徑。
  - 沒有預設路徑時,不要自己決定,先問我;尤其不要放在家目錄底下。
  - 問的時候給一個建議:專案內、被 git 忽略、看得出是什麼的資料夾(例如 `release/extension/<版本>/`)。
- 上游(別人維護的軟體)的問題一律記在 `~/.claude/upstream-issues.md`(本體在 dotfiles 的 `modules/claude/.claude/`):
  - 遇到上游的 bug 或限制,先查這份清單;沒有就新增一筆,寫明連結、影響的機器與版本、我們的繞過方式、修好後要還原什麼、最後檢查日期。
  - 優先用外部方式繞過(設定、腳本),不要改上游的原始碼或自己編譯修正版,除非我明確要求。
  - 動到相關設定、升級該軟體,或我問起時,用 `gh` 查最新狀態並更新清單;修好且裝到新版後,還原繞過方式,移到「Resolved」。

## 寫程式碼
各語言的寫法規則在 `~/.claude/rules/`。`coding.md` 沒有 `paths`,每次都載入;其他的只在用 Read/Write/Edit 碰到對應檔案時才載入(shell 腳本不會觸發)。改程式碼之前,先用 Read 讀過至少一個該類檔案,確保規則已載入(`/compact` 之後再讀一次);之後大量機械式修改可以用腳本,formatter、套件管理器、git 等工具不受限。

| 規則檔 | 適用 | 載入時機 |
|---|---|---|
| `coding.md` | 所有語言(含「註解一律用英文」) | 每次 |
| `rust.md` | Rust | `.rs` |
| `go.md` | Go(不分專案類型) | `.go` |
| `go-service.md` | Go 長駐服務(只在服務專案適用) | `.go` |
| `go-cli.md` | Go 指令列工具(只在 CLI 專案適用) | `.go` |
| `typescript.md` | TypeScript / JavaScript | `.ts`、`.tsx`、`.js`、`.mjs`、`.vue`… |
| `vue.md` | Vue | `.vue`、`composables/`、`stores/` |
| `nuxt.md` | Nuxt(只在 Nuxt 專案適用) | `nuxt.config.*`、`pages/`、`server/`… |
| `react.md` | React | `.jsx`、`.tsx`、`hooks/` |
| `nextjs.md` | Next.js(只在 Next.js 專案適用) | `next.config.*`、`app/`、`pages/`… |
| `python.md` | Python | `.py`、`pyproject.toml` |
| `dart.md` | Dart / Flutter | `.dart`、`pubspec.yaml` |
| `shell.md` | Shell 腳本 | `.sh`、`.bash`、`.zsh`、`bin/` |
| `scheduling.md` | 排程與探針(不限語言) | 每次 |

專案專屬的規則放在各專案的 `.claude/rules/`。

## 輸出清晰度

### 基本原則
- 結論先行,不要先鋪墊背景。
- 優先使用標題、清單、表格、程式碼區塊;避免大段連續文字與重複表達。
- 沒必要就不解釋背景知識,優先給結論和可執行步驟。

### 長度
- 簡單問題:不超過 5 行,不套用下面的結構。
- 普通技術問題:控制在 3-6 個小節內。
- 複雜問題:可以詳細,但要分層、分標題。

### 複雜問題的結構
只有複雜問題(排查、架構、多步驟操作)才用,簡單問題直接回答:

- **結論**:1-3 句話給出核心判斷。
- **推薦方案**:最推薦的做法,以及為什麼。
- **操作步驟**:編號列出。
- **注意事項**:只列真正重要的風險、限制或前提。
- **下一步**:一個明確的下一步動作。

技術問題可改用:結論、原因(簡短清單)、修改建議(檔案與修改點)、範例(可複製的指令或程式碼)、驗證方式。

### 修改程式碼後
只說明改了哪些檔案、改了什麼、如何驗證,不要輸出冗長的過程日誌。

