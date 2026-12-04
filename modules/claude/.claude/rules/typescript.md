---
paths:
  - "**/*.ts"
  - "**/*.tsx"
  - "**/*.mts"
  - "**/*.cts"
  - "**/*.js"
  - "**/*.jsx"
  - "**/*.mjs"
  - "**/*.cjs"
  - "**/*.vue"
---

# TypeScript / JavaScript 程式碼

共用規則在 `coding.md`;Vue 另見 `vue.md`,React 另見 `react.md`。這裡只放 TS / JS 特有、不分專案的。

## 語言與工具

- 新程式碼一律寫 TypeScript;專案已經是純 JS 的就照它,不在中途混進 TS 設定。
- 沿用專案的套件管理器(看 lock 檔:`pnpm-lock.yaml`、`package-lock.json`、`yarn.lock`、`bun.lock`),不混用;指令用 `package.json` 的 scripts。
- 格式和 lint 交給專案設定的工具(Prettier、ESLint、Biome),改完要乾淨;`eslint-disable` / `@ts-expect-error` 旁邊寫原因,不用 `@ts-ignore`。
- ES module(`import` / `export`),不用 `require`。
- Export 照專案既有的寫法;Vue SFC、Nuxt 的頁面和設定檔本來就是 default export。

## 型別

- `strict` 模式下不能有錯誤;不用 `any`,型別真的未知用 `unknown` 再收窄。
- 不用 `as` 硬轉來壓掉錯誤;外部資料(API 回應、`localStorage`、URL 參數)在邊界驗證(例如 zod)後才給型別。
- 固定的一組值可以用 `enum`,但用字串 enum(`Active = 'active'`),不用數字 enum 和 `const enum`;專案已經用字串 literal union 或 `as const` 物件的就照它。
- 有多種狀態的資料用 discriminated union(`{ status: 'loading' } | { status: 'ok'; data: T } | { status: 'error'; error: E }`),不用一堆可選欄位湊。
- 處理 union 的 `switch` 在 `default` 用 `const _exhaustive: never = x`,新增成員時編譯器會指出要改的地方。
- 能讓 TS 推斷的不重寫型別;export 出去的函式寫明參數和回傳型別。
- `type` 和 `interface` 照專案既有的用法;沒有慣例時物件形狀用 `interface`,union 和組合用 `type`。

## 寫法

- `const` 優先,需要重新指定才用 `let`,不用 `var`。
- 用 `===`;判斷「沒有值」用 `== null` 或 `??`,不用 `||` 給預設值(會吃掉 `0`、`''`、`false`)。
- 可選鏈 `?.` 只用在真的可能沒有的地方,不拿來掩蓋不該發生的 `undefined`。
- 不修改傳進來的參數和共用物件;更新陣列、物件用展開或 `map` / `filter` 產生新的。
- 數字和金額:注意浮點誤差,金額用整數(最小單位)或專門的套件;ID 超過 `Number.MAX_SAFE_INTEGER` 的用字串。
- 日期用專案已有的套件(dayjs、date-fns…);時間以 ISO 8601 / UTC 傳遞,顯示時才轉時區。

## 非同步與錯誤

- 用 `async` / `await`,不混用 `.then()` 鏈;每個 Promise 都要 `await`、`return` 或明確處理,不留浮動的 Promise。
- 彼此獨立的請求用 `Promise.all` / `Promise.allSettled` 並行,不逐一 await。
- `catch (e)` 裡的 `e` 是 `unknown`,先收窄(`e instanceof Error`)再用;不吞掉錯誤,至少記錄或往上丟。
- 丟出的是 `Error`(或它的子類別),不丟字串或物件。
- 可取消的工作(請求、計時器、事件監聽)要能清掉:`AbortController`、`clearTimeout`、`removeEventListener`。

## 安全

- 不用 `eval`、`new Function`;不把未清理的使用者輸入放進 `innerHTML` / `v-html`。
- 前端程式碼裡沒有秘密:會打包進前端的環境變數(`VITE_*`、`NUXT_PUBLIC_*` 等)都會被看到。

## 測試

- 沿用專案的測試框架(Vitest、Jest、Playwright);測試名稱是一句描述行為的話。
- 元件和頁面從使用者看到的東西測(文字、role、label),不依賴 class 名稱或內部狀態。
- 打 API 的地方在網路層攔截(例如 MSW)或注入假的 client,不 mock 一堆內部模組。
- 用 fake timer 固定時間,不靠 `setTimeout` 等待。
