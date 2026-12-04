---
paths:
  - "**/*.py"
  - "**/*.pyi"
  - "**/pyproject.toml"
---

# Python 程式碼

共用規則在 `coding.md`;這裡只放 Python 特有、不分專案的。

## 環境與工具

- 沿用專案的工具(看 lock 檔:`uv.lock`、`poetry.lock`、`requirements*.txt`);沒有慣例時用 `uv`。不裝到系統 Python,一律在專案的虛擬環境裡跑(`uv run ...`)。
- 依賴寫進 `pyproject.toml`,不手動 `pip install` 了事;版本由 lock 檔固定。
- 格式和 lint 用專案設定的工具;沒有設定時用 `ruff format` + `ruff check`。改完要乾淨,`# noqa` / `# type: ignore` 要寫規則代號和原因。
- 型別檢查用專案設定的(mypy、pyright);新程式碼要能通過。
- 單次執行的腳本開頭用 PEP 723 inline metadata 宣告依賴,用 `uv run script.py` 跑。

## 型別

- 公開的函式、方法都寫型別提示,參數和回傳都要;用新語法(`list[int]`、`X | None`),不用 `List`、`Optional`。
- 不用 `Any` 逃避;真的未知用 `object` 再收窄。
- 資料結構用 `@dataclass`(預設 `frozen=True`、`slots=True`),不傳來傳去的 `dict`;外部資料(API、設定檔、請求)在邊界用 pydantic 驗證。
- 固定的一組值用 `enum.Enum` / `StrEnum`,不用一排字串常數。
- 介面用 `typing.Protocol` 表達,不為了型別硬寫繼承。

## 寫法

- 不用可變的預設參數(`def f(items=[])`);用 `None` 再在函式裡建立。
- 檔案路徑用 `pathlib.Path`,不拼字串;讀寫檔案用 `with`,文字檔指定 `encoding="utf-8"`。
- 字串格式化用 f-string;log 訊息除外(見下方)。
- 不用 `from x import *`;import 分三組:標準函式庫、第三方、本專案(交給 ruff 排)。
- 時間用有時區的 `datetime`(`datetime.now(UTC)`),不用 naive datetime;金額用 `Decimal` 或整數最小單位,不用 `float`。
- 腳本的進入點包在 `def main()` + `if __name__ == "__main__":` 裡;模組被 import 時不執行任何事。
- 不用可變的模組層級變數當共用狀態;需要的東西從參數或建構子傳進去。

## 錯誤

- 捕捉具體的例外,不寫裸的 `except:` 或 `except Exception:` 吞掉一切;真的要在最外層攔全部,記錄完整 traceback 再處理。
- 轉換例外時保留原因:`raise ConfigError("missing key") from e`。
- 自訂例外繼承一個專案共用的基底類別;不用 `assert` 檢查執行時期的輸入(`-O` 會拿掉它)。
- 資源清理用 `with` / context manager,不靠 `finally` 手動關。

## Log

- 用 `logging`(每個模組 `logger = logging.getLogger(__name__)`),不用 `print` 輸出診斷訊息(CLI 給使用者看的輸出除外)。
- Log 用延遲格式化:`logger.warning("failed to sync %s", user_id)`,不用 f-string;記錄例外用 `logger.exception(...)` 帶出 traceback。

## 外部呼叫與安全

- HTTP 請求一定設 timeout(`httpx` / `requests` 預設不會逾時)。
- `subprocess` 傳 list 參數,不用 `shell=True`;要檢查結果用 `check=True`。
- 不用 `eval`、`exec`、`pickle` 處理不受信任的資料;YAML 用 `yaml.safe_load`。
- SQL 用綁定參數,不用 f-string 拼。

## Async

- async 函式裡不呼叫阻塞的東西(`requests`、`time.sleep`、同步檔案 I/O);用 async 版本或 `asyncio.to_thread`。
- 並行用 `asyncio.TaskGroup`,不留沒有人 await 的 task。

## 測試

- 用 `pytest`;測試名稱描述行為(`test_expired_token_is_rejected`)。
- 多組輸入用 `@pytest.mark.parametrize`;共用的準備用 fixture,放 `conftest.py`。
- 暫存檔用 `tmp_path`,環境變數和替換用 `monkeypatch`;不碰真的家目錄或網路。
- 例外用 `pytest.raises(XError, match=...)` 檢查。
