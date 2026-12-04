---
paths:
  - "**/*.rs"
---

# Rust code

## Follow the existing pattern

- Before writing, look at how the same kind of thing is done now (neighbouring files, the architecture in CLAUDE.md) and do it the same way. When that cannot be done, say so with the reason and let me decide before writing the exception.
- A new kind of thing (a message type, a state, an error, a setting) goes into the type that already exists and its one path: a new enum variant, a new `match` arm, the same functions as its kind. No string constant beside it, no hand-written `format!`, no special branch.
- Put code in the right layer and follow the naming of its neighbours.

## Naming

- Implementations are named after their backend: `Pg<Name>Repository`, `Redis<Name>Cache`, `Default<Name>Service`; test doubles `InMemory<Name>Cache` (in the file of the Redis one) or `Noop<Name>Cache` (`tests/common/mod.rs`).
- DTO files are `<resource>_req.rs` / `<resource>_resp.rs`, types `*Request`, `*QueryRequest`, `*Response`; service types `*Input` / `*Output`.
- A constant says its unit in its name (`*_SECS`, `*_MINUTES`, `*_HOURS`) or is a `Duration`; big numbers with `_` (`100_000`).
- A test is named by a sentence about the behaviour (`a_reading_of_0_is_no_value`), no `test_` prefix (the old decoder tests still have it).

## Comments and docs

- `///`: plain short English sentences saying what the item is or means, and when it is `None`; not how it is coded.
- `//`: a lowercase phrase that gives the reason (`// 0 is what the watch sends when it has not measured: no value`).
- A rule that comes from outside the code names its source and date: the vendor (`vendor, 2026-11-03`), the PDF, a measurement.
- A module that holds one concept starts with `//!` saying what it holds and where its neighbours are.
- A test whose reason is not obvious gets a `///`.

## Enums and fixed sets

- A set of related fixed values (the type words of a protocol, the names of states) is an enum (strum), not a row of loose `const &str`.
- A list that changes (device types `100, 102, 103`) is never written out: make it from its one source (the enum, the settings), so a new value cannot be forgotten.
- A string enum derives `strum::Display, EnumString` (`EnumIter` when every value is listed) with `#[strum(serialize_all = "snake_case")]`, and `#[serde(rename_all = "snake_case")]` when it is in JSON. A name that must stay fixed is set with `#[strum(serialize = "...")]`; with several, give `to_string`.
- A number enum stored in a table or sent as JSON is `#[repr(i16)]` + `Serialize_repr`/`Deserialize_repr` + `sqlx::Type` (`SMALLINT`), with `#[default] Unspecified = 0`.
- A protocol number enum is `num_enum::{FromPrimitive, IntoPrimitive}` with `#[num_enum(catch_all)] Other(n)`: an unknown value is kept as it came.
- A variant whose meaning is not plain from its name gets a `///`. `ErrorCode` and `ActivityAction` are contracts: add, never rename or remove.

## No value

- Missing or meaningless data is `None` (NULL), never a made-up 0 or default. A placeholder of the device becomes `None` where it is read: `Some(x).filter(|&v| v != 0)`, `(cond).then(|| ..)`, a small helper (`nonzero`).
- `unwrap_or_default()` only where empty really is the value: a list, a missing filter, an `Unspecified` enum.
- Code that depends on the time takes `now: DateTime<Utc>` (`status_at(now)`, `history_since(now)`) instead of calling `Utc::now()` inside, so a test can fix the time.

## Errors

- A message a user sees is `ServiceError::<Kind>(Reason::new(ErrorCode::X, "text").param("max", n))`; the new code goes into `ErrorCode` under its group comment, with a `///`. A plain `"text".into()` takes the generic code of its kind.
- Services return `ServiceResult<T>`, repositories `Result<T, sqlx::Error>`, caches `Result<T, CacheError>`; the service converts them.

## Traits

- Every repository, cache and service trait is `#[async_trait] pub trait X: Send + Sync`; each method is documented in the trait, with its preconditions ("call it in a transaction").
- A repository's filter and row structs sit at the top of its file; the filter derives `Default` and its fields are optional.

## Constants

- A product rule goes in `models/limits.rs`, a limit of the machine in `core/limits.rs`; a constant used by one file stays in that file.
- Every constant has a `///` saying why the number is what it is, and where else it is repeated (frontend, OpenAPI text).

## DTOs and handlers

- DTOs derive `Serialize` or `Deserialize` + `ToSchema` (`IntoParams` for a query) with `#[serde(rename_all = "camelCase")]`; the `///` of each field is the API doc.
- A request becomes an input by `impl From<XRequest> for XInput` (`into_input()` when it can fail), an output becomes a response by `impl From<XOutput> for XResponse`; defaults such as `page.unwrap_or(1)` go in that conversion.
- A `validator` rule carries `code = "..."` and `message`, and takes its limit from `models::limits` (`max = MAX_BULK_DEVICES`).
- Handlers take the request with `AppJson`, `AppQuery`, `AppPath`, never axum's `Json`/`Query`/`Path` extractors (`axum::Json` only wraps a response); return `ApiResult<impl IntoResponse>`, call `state.services.<x>`, and hold no logic.
- `#[utoipa::path]` lists every status, with a `description` that names the `ErrorCode`s of it.

## Logs

- `tracing::warn!(user_id = %id, error = %e, "lowercase message")`: the macro fully qualified (no `use tracing`), the error as `error = %e`, the message in lowercase saying what was not done.

## Tests

- Unit tests are `#[cfg(test)] mod tests { use super::*; ... }` at the end of the file; helpers shared across modules are `#[cfg(test)] pub(crate) fn` (`secs`, `beacon`, `test_settings`).
- Times are fixed where order or a window matters: `Utc.with_ymd_and_hms(2026, 10, 1, 8, 0, 0).unwrap() + Duration::minutes(m)` behind a local `t(..)`/`at(..)`.
- An e2e test builds its services with the `make_*_service*` helpers and the stubs of `tests/common/mod.rs`, inserts records with `TestRecord::insert`, accounts with `unique_account(prefix)`; a new shared helper goes there, not in the test file.
- Doubles are the hand-written `InMemory*`/`Noop*` stubs or a real Postgres; no new `mockall` mocks.
- A regression test is a sentence naming the case, with the smallest literal input and a comment on its bytes.
