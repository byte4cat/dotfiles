# 排程與探針(CronCreate、ScheduleWakeup 等)

沒有 `paths`,每次都載入。適用於我要求「幾點檢查一次、條件成立就做某件事」這類排程。

## 設定時

- 先確認需不需要探針:9950x 上「工作做完就休眠」已經自動處理(見最後一節),除非我另有要求,不用再設。
- prompt 要寫明**有效時間範圍**(例如「只在 01:00–05:00 動作」)和結束條件,不要只寫要做的事。
- 會讓電腦休眠、關機的探針,prompt 要寫明:任務做完就刪掉剩下的探針。
- 回覆裡告訴我各探針的 job id 和實際觸發時間。

## 觸發時

- 先看現在時間。休眠叫醒後才補跑的探針,**超過有效時間範圍就不動作**(不 suspend、不關機、不送出),只回一行「已過時、未執行」。
- 我已經回來在用電腦(對話裡剛有我的訊息)時,會打斷我的動作一律不做,即使條件成立。
- 任務已經結束(已經 suspend 過、我說不用了),直接用 CronDelete 刪掉剩下的探針,不必再問。

## 被擋住時

- suspend 被防休眠設定(systemd-inhibit)擋住或需要 polkit 驗證時,不要想辦法繞過(關掉別的程式、改設定、換權限更高的指令);記下原因、回報給我,等我決定。

## 9950x 的休眠

- hypridle 閒置 30 分鐘後交給 `byte4work-idle-suspend`,等到下列都沒有了才 suspend:Power Menu 的 Display Off、30 分鐘內的 Claude Code 活動、SSH 連線、Ollama 載入中的模型。用 `byte4work-idle-suspend status` 看目前卡在哪一項,`journalctl -t byte4work-idle-suspend` 看紀錄。
- Display Off 只擋閒置休眠(`$XDG_RUNTIME_DIR/byte4work-keep-awake`),不擋明確的 `systemctl suspend`;要立刻休眠直接執行即可。
