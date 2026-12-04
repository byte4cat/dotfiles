---
paths:
  - "**/*.vue"
  - "**/composables/**/*.ts"
  - "**/stores/**/*.ts"
---

# Vue 程式碼

共用規則在 `coding.md`,TS 的規則在 `typescript.md`;這裡只放 Vue 特有、不分專案的。專案用 Nuxt 時,照 Nuxt 的慣例(auto-import、`useFetch` / `useAsyncData`、目錄結構)。

## 元件

- Vue 3 + `<script setup lang="ts">` + Composition API;不寫新的 Options API 元件(既有的不主動改)。
- 檔案順序:`<script setup>`、`<template>`、`<style>`;照專案既有的順序為準。
- 元件名稱 PascalCase、多個字(`UserCard.vue`,不用 `Card.vue`);基礎元件加共同前綴(`BaseButton`、`AppDialog`)。
- 一個元件做一件事;template 太長或邏輯太多時,拆子元件或抽 composable。

## Props 與 emits

- Props 用型別宣告:`defineProps<{ userId: string; compact?: boolean }>()`,預設值用 `withDefaults` 或 props 解構預設值(Vue 3.5+)。
- Emits 用型別宣告:`defineEmits<{ save: [user: User]; close: [] }>()`;事件名稱用 camelCase 宣告,template 裡用 kebab-case。
- Props 是唯讀的:不直接改 prop;需要雙向綁定用 `defineModel()`。
- 不傳整個大物件只為了用其中一兩個欄位;props 越少越好測。

## 響應式

- 預設用 `ref`;`reactive` 只用在不會被整個替換的物件。不解構 `reactive` 物件(會失去響應),要解構用 `toRefs`。
- 衍生的值用 `computed`,不用 `watch` 去同步另一個 ref;`computed` 裡不做副作用。
- `watch` 只用在真的有副作用的時候(請求、寫入 storage);指定要看的來源,少用 `deep: true` 和 `watchEffect` 大範圍追蹤。
- 大型、不需要深層響應的資料(圖表資料、地圖物件)用 `shallowRef` 或 `markRaw`。

## Template

- `v-for` 一定有穩定、唯一的 `:key`(資料的 ID),不用 index。
- `v-if` 和 `v-for` 不放在同一個元素上;先用 `computed` 過濾。
- Template 裡只放簡單的運算式;複雜的條件和格式化移到 `computed` 或函式。
- 不用 `v-html` 顯示使用者輸入;真的需要時先清理(例如 DOMPurify)。
- 可點擊的東西用 `<button>` / `<a>`,不用 `<div @click>`;表單元素有 label,圖片有 `alt`。

## Composable 與狀態

- 可重用的邏輯抽成 `useXxx` composable,放 `composables/`,回傳 ref 和函式;在 `setup` 頂層同步呼叫。
- Composable 註冊的東西(事件監聽、計時器、訂閱)在 `onUnmounted` / `onScopeDispose` 清掉。
- 跨頁面共用的狀態用 Pinia(setup store 寫法);只有一個元件用的狀態留在元件裡,不放 store。
- Store 只處理狀態和 API 呼叫,不操作 DOM、不跳頁;跳頁在元件或 middleware 裡做。

## 資料取得

- API 呼叫集中在一層(`api/`、composable 或 Nuxt 的 `useFetch`),元件不直接散落 `fetch`。
- 每個請求都處理三種狀態:載入中、成功、失敗;失敗要顯示給使用者,不只 `console.error`。
- 元件卸載或參數變化時,取消或忽略過期的請求結果。

## 樣式

- 照專案的樣式方案(Tailwind、UnoCSS、scoped CSS、UI 套件);不混入另一種。
- 元件樣式用 `scoped`;要改子元件用 `:deep()`,不寫全域覆蓋。
- 顏色、間距用設計 token / 主題變數,不寫死色碼。
