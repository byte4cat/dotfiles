---
paths:
  - "**/*.rs"
---

# Rust 程式碼

共用規則(順著既有模式、固定值、時間、註解、測試)在 `coding.md`;這裡只放 Rust 特有、不分專案的。專案專屬的(型別名稱、目錄、helper)在各專案的 `.claude/rules/`。

## 命名

- 常數名稱標單位(`*_SECS`、`*_MINUTES`、`*_HOURS`)或用 `Duration`;大數字用 `_` 分隔(`100_000`)。
- 測試名稱是一句描述行為的話(`an_expired_token_is_rejected`),不加 `test_` 前綴。

## 註解與文件

- `///`:用簡短英文句子說明這個項目是什麼、代表什麼,以及什麼時候是 `None`;不說它怎麼寫的。
- `//`:小寫的片語,說明原因(`// retry once: the first call after idle often times out`)。
- 只放一個概念的 module,開頭用 `//!` 說明它放什麼、相鄰的東西在哪裡。
- 原因不明顯的測試加 `///`。

## 型別與所有權

- 參數用借用的型別(`&str`、`&[T]`、`impl AsRef<Path>`),回傳擁有的值;不為了過編譯而 `clone()`,真的要 clone 時想一下所有權該怎麼放。
- ID、單位這類值用 newtype(`struct UserId(i64)`),不讓不同意義的數字互相傳錯。
- 數字轉型用 `TryFrom` / `try_into()`,不用可能截斷或變號的 `as`。
- 可見度給最小的:預設不 `pub`,跨 module 用 `pub(crate)`。
- 迭代器優先於手寫索引迴圈;`Option` / `Result` 用 `?`、`map`、`ok_or_else` 串,不層層 `match`。

## 錯誤

- Library 程式碼回傳 `thiserror` 的型別化錯誤;`anyhow` 只用在啟動流程和 binary。
- 測試以外不用 `unwrap()`;只有失敗代表程式本身有 bug 時(常數一定合法)用 `expect("why it cannot fail")`。
- 自己的 enum 做 `match` 時不寫 `_ =>`,讓新增 variant 時編譯器指出每個要處理的地方。

## Async

- async 路徑裡不做阻塞的事(檔案 I/O、CPU 重的計算、同步鎖等待):用 async 版本或 `spawn_blocking`。
- `std::sync::Mutex` 的 guard 不跨 `.await`;需要時用 `tokio::sync::Mutex`,或先把資料取出來再 await。
- `tokio::spawn` 出去的工作要有人收 `JoinHandle` 或有關閉的方式;不留孤兒 task。
- Channel 用有界的,滿了怎麼辦要明確決定(等待、丟棄、回報)。

## 工具

- `cargo fmt`、`cargo clippy` 沒有 warning;`#[allow(...)]` 旁邊要寫原因。
- 固定的 SQL 用 `sqlx::query!` / `query_as!`(編譯期檢查);動態組出來的用 `QueryBuilder` 加綁定參數。

## Enum

- 字串 enum derive `strum::Display, EnumString`(需要列出所有值時加 `EnumIter`),加 `#[strum(serialize_all = "snake_case")]`;會出現在 JSON 裡的再加 `#[serde(rename_all = "snake_case")]`。名稱必須固定的用 `#[strum(serialize = "...")]`;有多個時給 `to_string`。
- 協定的數字 enum 用 `num_enum::{FromPrimitive, IntoPrimitive}` 加 `#[num_enum(catch_all)] Other(n)`:未知的值原樣保留。
- 名稱看不出意義的 variant 加 `///`。

## Log

- `tracing::warn!(user_id = %id, error = %e, "lowercase message")`:macro 用完整路徑(不 `use tracing`),錯誤寫成 `error = %e`。

## 測試

- 單元測試放在檔案結尾的 `#[cfg(test)] mod tests { use super::*; ... }`;跨 module 共用的 helper 是 `#[cfg(test)] pub(crate) fn`。
- 固定時間的寫法:`Utc.with_ymd_and_hms(2026, 10, 1, 8, 0, 0).unwrap() + Duration::minutes(m)`,包在區域的 `t(..)`/`at(..)` 後面。
- 不新增 `mockall` mock。
- 回歸測試的輸入是最小的字面值,輸入的意義不明顯時加註解。
