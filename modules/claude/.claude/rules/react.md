---
paths:
  - "**/*.jsx"
  - "**/*.tsx"
  - "**/hooks/**/*.ts"
  - "**/hooks/**/*.js"
---

# React 程式碼

共用規則在 `coding.md`,TS 在 `typescript.md`;這裡只放 React 特有、不分專案的。專案用 Next.js 時另見 `nextjs.md`。

## 元件

- 只寫 function component + hooks;不寫新的 class component(error boundary 或既有的除外)。
- 元件名稱 PascalCase,檔名照專案慣例;一個檔案一個主要元件,只給它用的小元件可以放同檔。
- Props 用型別宣告(`type UserCardProps = { userId: string; compact?: boolean }`),在參數解構並給預設值;不用 `React.FC`,除非專案已經這樣寫。
- 一個元件做一件事;JSX 太長或邏輯太多時,拆子元件或抽 custom hook。
- 元件要是純的:同樣的 props 和 state 產生同樣的畫面,render 時不做副作用(請求、改外部變數、寫 storage)。

## Hooks

- 遵守 hooks 規則:只在元件或 custom hook 的頂層呼叫,不放在條件、迴圈、提早 return 之後;交給 `eslint-plugin-react-hooks` 檢查。
- 可重用的邏輯抽成 `useXxx` custom hook;不需要 hook 的純函式就寫成一般函式。
- 依賴陣列照實列出,不用 `eslint-disable` 壓掉 `exhaustive-deps`;依賴太多代表 effect 該拆或該移出元件。

## State

- 能算出來的值直接在 render 時算,不存成另一個 state,也不用 `useEffect` 同步。
- State 放在需要它的最低共同父層;不為了「以後可能用到」往上提。
- 不直接修改 state:更新物件和陣列用展開或 `map` / `filter` 產生新的;依賴前一個值時用 updater(`setCount(c => c + 1)`)。
- 相關的多個 state 一起變時,合成一個物件或用 `useReducer`;用 discriminated union 表達狀態,不用多個 bool 湊。
- 要在 props 改變時重設 state,用 `key` 讓元件重新掛載,不寫 effect 去重設。

## Effect

- `useEffect` 只用在跟外部系統同步(訂閱、計時器、DOM API、第三方 widget);事件造成的結果寫在 event handler 裡。
- 每個 effect 都有 cleanup:取消訂閱、清計時器、`AbortController` 取消請求。
- 不在 effect 裡手寫資料取得;用專案的資料層(TanStack Query、SWR、框架的 loader / Server Component)。

## 效能

- 先寫對、量過再優化;不預先到處包 `useMemo` / `useCallback` / `memo`(專案有開 React Compiler 時更不用手寫)。
- 需要優化時:昂貴的計算用 `useMemo`,傳給 `memo` 子元件的函式用 `useCallback`;長列表用虛擬化。
- Context 放不常變的東西(主題、目前使用者);常變的值拆成獨立的 context 或用狀態管理套件,避免整棵樹重新 render。

## JSX

- 列表的 `key` 用穩定、唯一的 ID,不用 index。
- 條件渲染小心 `0`:`{count > 0 && <List />}`,不寫 `{count && <List />}`。
- 不用 `dangerouslySetInnerHTML` 顯示使用者輸入;真的需要時先清理(例如 DOMPurify)。
- 可點擊的東西用 `<button>` / `<a>`,不用 `<div onClick>`;表單元素有 `<label>`,圖片有 `alt`。
- 表單優先用 uncontrolled + 表單套件(React Hook Form 等)或框架的 form action;controlled input 只在需要即時反應時用。

## 錯誤

- 用 error boundary 包住可能失敗的區塊,顯示可恢復的錯誤畫面,不讓整頁白掉。
- 非同步失敗(請求、送出)在 UI 上顯示,不只 `console.error`。

## 測試

- 用 Testing Library 從使用者的角度測:用 role、label、文字找元素,用 `userEvent` 操作;不測 state 或內部實作。
- 非同步的結果用 `findBy*` / `waitFor` 等待,不用固定的 sleep。
