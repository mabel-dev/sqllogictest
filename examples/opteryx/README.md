# Opteryx external-engine driver

Run sqllogictest `.slt` files against [Opteryx](https://github.com/mabel-dev/opteryx)
via the `external` engine bridge.

## How it works

`opteryx_driver.py` is a stdin/stdout subprocess that speaks the JSON protocol
defined in [`sqllogictest-engines/src/external.rs`](../../sqllogictest-engines/src/external.rs):

- in : `{"sql": "..."}`
- out: `{"result": [["c1","c2"], ...]}` or `{"err": "..."}`

It keeps a single `opteryx.session()` alive for the lifetime of the process so
session-local state (variables bound with `let`, etc.) survives across queries
within a `.slt` file.

## Running

Make sure the `opteryx` package is importable. If you have a source checkout,
point `PYTHONPATH` at it:

```sh
PYTHONPATH=/path/to/opteryx-core \
  cargo run --release -p sqllogictest-bin -- \
    --engine external \
    --external-engine-command-template "python3 examples/opteryx/opteryx_driver.py" \
    examples/opteryx/smoke.slt
```

## Cell formatting

`_format_cell` in the driver applies sqllogictest conventions:

- `None` -> `NULL`
- empty string -> `(empty)`
- `bool` -> `1` / `0`
- `float` / `Decimal` -> `%.3f`
- `bytes` -> UTF-8 decoded (Opteryx string columns come back as bytes)
- lists/tuples -> bracketed comma-separated

Adjust to taste if your `.slt` corpus expects different conventions
(e.g. integer-only floats or different precision).

## Known caveats

- The external-engine bridge does not currently propagate column types back to
  sqllogictest (`external.rs` returns an empty types vector), so the
  `query III` type-letter header is parsed but not strictly enforced.
- Opteryx is primarily an analytical engine over external connectors; many
  `.slt` corpora that rely on `CREATE TABLE` / `INSERT` will need fixtures
  set up via Opteryx's memory connectors instead.
