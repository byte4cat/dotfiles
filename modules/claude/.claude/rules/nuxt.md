---
paths:
  - "**/nuxt.config.*"
  - "**/app.vue"
  - "**/app.config.*"
  - "**/pages/**"
  - "**/layouts/**"
  - "**/middleware/**"
  - "**/plugins/**"
  - "**/server/**"
  - "**/composables/**"
---

# Nuxt 程式碼

**只在 Nuxt 專案適用**(有 `nuxt.config.*`);一般 Vue 專案剛好有 `pages/` 之類的目錄時,忽略這份。共用規則在 `coding.md`,TS 在 `typescript.md`,Vue 在 `vue.md`;這裡只放 Nuxt 特有的。

## 版本與結構

- 先看 `package.json` 的 Nuxt 版本和 `nuxt.config` 照它寫:Nuxt 4 的程式碼在 `app/` 底下(`app/pages`、`app/components`…),`server/` 和 `shared/` 在根目錄;Nuxt 3 預設在根目錄。
- 目錄有固定意義,東西放對地方:`pages/` 路由、`layouts/` 版面、`middleware/` 路由 middleware、`plugins/` 啟動時執行、`server/api/` 和 `server/routes/` 後端端點、`composables/` 和 `utils/` 自動 import。
- 指令用 `nuxi`(`nuxi dev`、`nuxi typecheck`)或 `package.json` 的 scripts;型別檢查要乾淨。

## Auto-import

- Vue API(`ref`、`computed`)、Nuxt composable(`useRoute`、`useFetch`)、`components/`、`composables/`、`utils/` 都自動 import,不要手動 import,跟專案其他檔案保持一致;專案關掉 auto-import 的就照它。
- `composables/` 只掃頂層檔案;放子目錄的要在 `nuxt.config` 的 `imports.dirs` 加上,或從頂層 re-export。
- 元件名稱由路徑組成(`components/user/Card.vue` → `<UserCard>`);檔名和目錄不要重複前綴。

## 資料取得

- 在 `setup` 裡取得頁面要的資料用 `useFetch` / `useAsyncData`,它們會把 server 端的結果帶到 client,不會打兩次。
- 使用者操作(按鈕、送出表單)觸發的請求用 `$fetch`;不要在 `setup` 頂層直接 `await $fetch`(SSR 時 server 和 client 各打一次)。
- `useAsyncData` 給穩定、唯一的 key;參數會變的用 `watch` 選項或傳 ref / getter 讓它自動重抓。
- 用回傳的 `status` / `error` 處理載入中和失敗,不只看 `data` 有沒有值。
- 不需要在首屏出現的資料用 `lazy: true` 或 `server: false`,不擋住頁面。
- 只取需要的欄位(`pick`、`transform`),減少塞進 payload 的資料量。

## SSR 與 hydration

- `window`、`document`、`localStorage` 只能在 client 用:放進 `onMounted`、`<ClientOnly>`,或用 `import.meta.client` 判斷。
- Server 和 client 算出來的結果要一樣:不在 render 時用 `Math.random()`、`Date.now()`、使用者時區格式化;需要時在 client 端 mounted 後再算,或用 `useState` 由 server 決定。
- 只能在 client 執行的 plugin 用 `.client.ts` 後綴,只在 server 的用 `.server.ts`。

## 狀態

- 不在模組頂層宣告 `ref` 當共用狀態:SSR 時所有請求會共用同一份,資料會漏給別的使用者。用 `useState('key', () => init)` 或 Pinia。
- `useState` 的值要能序列化成 JSON(不放 class 實例、函式、`Map`)。
- Nuxt composable(`useRoute`、`useState`、`useNuxtApp`…)只在 `setup`、plugin、middleware、其他 composable 裡同步呼叫;`await` 之後再呼叫可能拿不到 context。

## 設定與環境變數

- 設定放 `runtimeConfig`,用 `useRuntimeConfig()` 讀;不在程式碼裡直接讀 `process.env`。
- 只有 `runtimeConfig.public` 會送到瀏覽器;秘密(API key、資料庫密碼)只放非 public 的部分,也只在 `server/` 裡讀。
- 執行時期用 `NUXT_` / `NUXT_PUBLIC_` 開頭的環境變數覆蓋,對應 `runtimeConfig` 的 key。
- 不會因環境改變的公開設定(主題、功能開關)用 `app.config.ts`。

## 路由與 middleware

- 頁面間跳轉用 `<NuxtLink>` 和 `navigateTo()`,不用 `<a href>` 或 `window.location`(外部連結除外)。
- Middleware 用 `defineNuxtRouteMiddleware`,回傳 `navigateTo()` / `abortNavigation()` 來改變導向,不直接改 router。
- 權限檢查在 middleware 做;但前端的檢查只是體驗,真正的權限要在後端。
- 頁面的 meta 和 SEO 用 `definePageMeta`、`useSeoMeta` / `useHead`。

## Server(Nitro)

- `server/api/` 的 handler 用 `defineEventHandler`;輸入用 `getValidatedQuery` / `readValidatedBody` 加 schema(例如 zod)驗證。
- 錯誤用 `createError({ statusCode, statusMessage })` 丟出,不回傳自己湊的錯誤物件。
- Server 端呼叫外部 API 用 `$fetch` 並設 timeout;前端只打自己的 `server/api`,不直接把外部 API 的 key 帶到前端。
- `server/utils/` 的函式在 server 內自動 import;client 和 server 共用的型別、純函式放 `shared/`(Nuxt 4)。

## 錯誤頁

- 全站錯誤頁用根目錄的 `error.vue`;區塊內的錯誤用 `<NuxtErrorBoundary>`。
- 頁面找不到資料時 `throw createError({ statusCode: 404, fatal: true })`,不要顯示空白頁。
