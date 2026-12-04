---
paths:
  - "**/*.dart"
  - "**/pubspec.yaml"
  - "**/analysis_options.yaml"
---

# Dart / Flutter 程式碼

共用規則在 `coding.md`;這裡只放 Dart / Flutter 特有、不分專案的。

## 工具

- 格式用 `dart format`;`flutter analyze`(或 `dart analyze`)沒有警告,lint 規則照 `analysis_options.yaml`(沒有就用 `flutter_lints` / `lints`)。`// ignore:` 要寫規則名稱和原因。
- 依賴用 `flutter pub add` / `dart pub add` 加進 `pubspec.yaml`,`pubspec.lock` 進版控(app)。
- 產生的程式碼(`*.g.dart`、`*.freezed.dart`)不手改;改來源後跑 `dart run build_runner build --delete-conflicting-outputs`。
- 專案有 FVM 或指定 Flutter 版本時,用那個版本。

## 語言

- Null safety:不用 `!` 硬解,除非前面剛檢查過且無法用流程收窄;用 `?.`、`??`、`if (x case final v?)` 或提早 return。
- 能用 `final` 就用;編譯期常數用 `const`。
- 資料類別不可變:欄位 `final`、建構子 `const`,更新用 `copyWith`;專案有用 freezed 就照它。
- 固定的一組值用 `enum`(需要附帶資料時用 enhanced enum);有多種狀態的資料用 `sealed class` + `switch` 窮舉,不用 `default` 吃掉新的子類別。
- JSON 轉換集中在 model 的 `fromJson` / `toJson`(手寫或 `json_serializable`),不在 UI 裡直接讀 `Map<String, dynamic>`。
- 不用 `dynamic` 逃避型別;外部資料轉成型別化的 model 後再往下傳。
- 命名照 Dart 慣例:型別 `UpperCamelCase`,其他 `lowerCamelCase`,檔名 `snake_case.dart`;私有的用 `_` 前綴。

## 非同步與錯誤

- `Future` 都要 `await` 或明確處理;刻意不等的用 `unawaited(...)` 標出來。
- 捕捉具體的例外(`on SocketException catch (e)`),不寫沒有型別的 `catch (e)` 吞掉;重新丟出用 `rethrow` 保留 stack trace。
- `Stream` 的訂閱要在不用時 `cancel()`。

## Widget

- 拆小 widget 用新的 `StatelessWidget` / `StatefulWidget` 類別,不用回傳 widget 的私有方法(`_buildHeader()`),讓 Flutter 能各自重建、可以 `const`。
- 能 `const` 的建構子和 widget 實例都加 `const`。
- `build` 要是純的:不在裡面做請求、建立 controller、改狀態;它可能被呼叫很多次。
- `StatefulWidget` 建立的 controller(`TextEditingController`、`AnimationController`、`ScrollController`)、訂閱、計時器在 `dispose()` 釋放。
- `await` 之後要用 `BuildContext` 前先檢查 `if (!context.mounted) return;`(State 裡用 `mounted`)。
- 列表用 `ListView.builder` 等延遲建立的版本;項目會重排時給 `Key`(用資料的 ID)。
- 顏色、字型、間距從 `Theme.of(context)` / 專案的 theme 取,不寫死;文字走專案的 l10n(`AppLocalizations`),不寫死字串。
- 版面要適應不同螢幕:用 `LayoutBuilder` / `MediaQuery` 判斷,不假設固定尺寸;可點的東西有足夠大小和語意(`Semantics`、`tooltip`)。

## 狀態與架構

- 狀態管理照專案用的方案(Riverpod、Bloc、Provider…),不混入另一種;只有一個 widget 用的暫時狀態留在 `State` 裡。
- UI 不直接打 API 或讀資料庫:經過 repository / service 層,方便替換和測試。
- 導覽照專案的方案(go_router 等),路由定義集中在一處。

## 平台

- 平台差異用 `Platform` / `kIsWeb` 判斷並集中處理,不散落在各 widget。
- 秘密不寫在 Dart 程式碼裡(app 可以被反編譯);設定用 `--dart-define` / `--dart-define-from-file`。

## 測試

- 邏輯用 `test`,widget 用 `testWidgets` + `WidgetTester`,用文字、`Key`、型別找元素。
- 依賴用手寫的 fake 注入(或專案已用的 mocktail);不打真的網路。
- 動畫和計時用 `tester.pump` / `pumpAndSettle` 推進,不用真的等待。
