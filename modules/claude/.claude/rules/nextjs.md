---
paths:
  - "**/next.config.*"
  - "**/middleware.ts"
  - "**/middleware.js"
  - "**/proxy.ts"
  - "**/proxy.js"
  - "**/instrumentation.ts"
  - "**/app/**"
  - "**/pages/**"
  - "**/src/app/**"
  - "**/src/pages/**"
---

# Next.js 程式碼

**只在 Next.js 專案適用**(有 `next.config.*`);其他專案剛好有 `app/`、`pages/` 目錄時,忽略這份。共用規則在 `coding.md`,TS 在 `typescript.md`,React 在 `react.md`;這裡只放 Next.js 特有的。

## 版本與 router

- 先看 `package.json` 的 Next 版本,照那個版本的行為寫;版本間差異大的地方(快取預設值、`params` 是不是 Promise、`fetch` 行為)不要憑印象。
- 專案用 App Router(`app/`)就照 App Router 的做法;用 Pages Router(`pages/`)就照它;不在同一個功能裡混用兩種。
- 檔案慣例有固定意義:`page`、`layout`、`loading`、`error`、`not-found`、`route`、`template`;放對檔名,不自己發明。

## Server 與 Client Component(App Router)

- 預設是 Server Component;只有需要 state、effect、事件、瀏覽器 API 的元件才加 `'use client'`,而且盡量放在葉節點,不在 layout 或大元件上整塊加。
- Server Component 可以直接 `await` 資料、讀資料庫;Client Component 不能 import server 專用的程式碼。
- 只在 server 執行的模組(資料庫、秘密)開頭 `import 'server-only'`,誤 import 到 client 時會在建置時報錯。
- 從 Server 傳給 Client Component 的 props 要能序列化(不傳函式、class 實例、`Date` 以外的特殊物件),也不傳整個資料庫物件,只傳畫面需要的欄位。
- 需要 client 互動的 provider(主題、TanStack Query)包成一個 client 元件,在 layout 裡用它包 `children`。

## 資料取得與快取

- 在 Server Component 裡取資料,不在 client 用 `useEffect` 抓首屏資料。
- 彼此獨立的請求並行(`Promise.all`),避免 waterfall;慢的區塊用 `<Suspense>` 包起來串流,不擋住整頁。
- 快取行為寫清楚,不依賴預設值:`fetch` 的 `cache` / `next.revalidate`、route segment config(`dynamic`、`revalidate`),或專案用的 `'use cache'`;使用者專屬的資料不能被快取共用。
- 資料變更後用 `revalidatePath` / `revalidateTag` 讓快取失效。

## Server Actions 與 Route Handlers

- Server Action(`'use server'`)是公開的 HTTP 端點:每一個都要自己驗證輸入(例如 zod)、檢查登入和權限,不相信 client 傳來的任何東西。
- 表單送出優先用 Server Action + `useActionState` / `useFormStatus`;給外部或非表單呼叫的 API 用 `app/**/route.ts` 的 Route Handler。
- 錯誤:預期中的錯誤(驗證失敗)回傳給表單顯示;非預期的錯誤丟出,交給 `error.tsx`。
- 找不到資料用 `notFound()`,需要跳轉用 `redirect()`;它們會丟出特殊例外,不要包在吞掉錯誤的 `try/catch` 裡。

## 路由與 middleware

- 頁面間跳轉用 `next/link` 的 `<Link>` 和 `useRouter` / `redirect()`,不用 `<a href>` 或 `window.location`(外部連結除外)。
- 動態參數照版本取得(Next 15 起 `params`、`searchParams` 是 Promise,要 `await`)。
- `middleware`(Next 16 起改名 `proxy`)只做輕量的事(導向、改 header、粗略的登入檢查);可用的 runtime 照版本(舊版只有 edge,不能用 Node API)。真正的權限檢查要在資料存取的地方再做一次。

## 設定與環境變數

- 只有 `NEXT_PUBLIC_` 開頭的環境變數會打包進瀏覽器;秘密不能加這個前綴,只在 server 端讀。
- `NEXT_PUBLIC_*` 在建置時就被寫死,不能靠執行時期的環境變數改;要執行時期可變的公開設定,從 server 傳下去。

## 內建元件與 metadata

- 圖片用 `next/image`(給 `width` / `height` 或 `fill` + `sizes`),字型用 `next/font`,第三方 script 用 `next/script`。
- SEO 用 Metadata API(`export const metadata` / `generateMetadata`),不在元件裡手寫 `<head>`。

## 錯誤與載入

- 每個重要的 route segment 都有 `loading.tsx` 和 `error.tsx`(`error.tsx` 必須是 client component);全站的用 `global-error.tsx`。
- 404 用 `not-found.tsx`,不顯示空白頁。
