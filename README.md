# dbt intro: the smallest useful dbt project

A self-contained demo of [dbt](https://www.getdbt.com/) with almost no code:

| Principle | Where |
|---|---|
| Sandboxed install, one command | `pyproject.toml` + `uv.lock` → local `.venv/` |
| Simple config | `dbt_project.yml` (about 10 lines), `profiles.yml` lives in the repo |
| Dev / prod profiles | two targets in `profiles.yml` |
| Two models with a dependency | `stg_orders` → `customer_revenue` via `ref()` |
| One SQLite database per environment | `data/dev.db`, `data/prod.db` |

Nothing is installed globally and nothing outside this folder is touched
(no `~/.dbt/`, no system Python, no database server).

## 1. Prerequisite: uv

The only tool you need is [uv](https://docs.astral.sh/uv/). Install it once:

```bash
curl -LsSf https://astral.sh/uv/install.sh | sh
```

(or `brew install uv` if you use Homebrew). You do **not** need Python installed:
uv downloads the pinned version (`.python-version`) into its own cache if needed.

## 2. Install dependencies into the sandbox

```bash
uv sync
```

This creates `.venv/` inside the repo with the exact versions from `uv.lock`
(`dbt-core` 1.10 + `dbt-sqlite` 1.10). Prefix every dbt command with `uv run`;
there is no virtualenv to activate.

## 3. Build in dev (the default target)

```bash
uv run dbt build
```

`dbt build` loads the seed CSV, builds both models in dependency order and runs
the tests. Everything lands in `data/dev.db`.

## 4. Build in prod

```bash
uv run dbt build --target prod
```

Same code, different target: everything lands in `data/prod.db`.

## 5. Look at the result

```bash
uv run dbt show --select customer_revenue
```

```bash
uv run dbt show --select customer_revenue --target prod
```

The `built_for` column shows which environment built each table.

## How it fits together

```
seeds/raw_orders.csv          raw data, loaded by `dbt seed` (no SQL)
        │  ref('raw_orders')
        ▼
models/stg_orders.sql         model 1: clean + filter completed orders
        │  ref('stg_orders')
        ▼
models/customer_revenue.sql   model 2: revenue per customer
```

`ref()` is how dbt learns the dependencies: it always builds `stg_orders` before
`customer_revenue`, and points each `ref` at the right database for the chosen target.

- **`profiles.yml`**: *where* to build. The `dev` target (default) writes to
  `data/dev.db`, the `prod` target writes to `data/prod.db`. dbt picks this file up
  automatically because it sits in the project root.
- **`dbt_project.yml`**: *what* to build: project name, folders, and "make every
  model a table".
- **`models/schema.yml`**: optional built-in `unique` / `not_null` tests.

## Optional extras

```bash
uv run dbt docs generate && uv run dbt docs serve   # lineage graph in the browser
```

Start over by deleting the databases and build artefacts:

```bash
rm -rf data/*.db target logs
```
