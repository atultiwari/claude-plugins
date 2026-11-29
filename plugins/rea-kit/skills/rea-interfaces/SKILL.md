---
name: rea-interfaces
description: Give a rebuilt (or any) app a command-line interface with JSON output and an MCP server, from the first features on, so AI agents, comparison tests and scripts can call its features directly. Use when setting up a rebuild's interface layer, adding a feature's CLI command or MCP tool, or exposing an app to Claude or other assistants.
---

# rea-interfaces: CLI and MCP from the start

Build every feature once, as a **core function** with typed inputs and a JSON-serialisable result. Three thin
front ends call it:

```
            ┌──────────── UI (web, desktop, mobile)
core ───────┼──────────── CLI: `app <command> --json`
functions   └──────────── MCP server: one tool per feature
```

Why from the start: comparison tests call the CLI or core directly (fast, no UI driving); agents can explore and
check the rebuild while it is being built; adding a front end later means touching every feature again.

## Rules

1. One core function per feature, no I/O or UI inside it. Inputs validated at the boundary (CLI arguments, MCP
   tool input, HTTP request) with one shared schema.
2. Every new feature adds, in the same commit: the core function, its CLI command, its MCP tool, and a test that
   calls the CLI with `--json` and checks the result.
3. Output is stable JSON: `{"success": true, "data": ..., "error": null}`; errors use the same envelope and a
   non-zero exit code.
4. The MCP server only calls core functions. Tools are read-only unless a feature truly writes; a writing tool
   says so in its description and asks for confirmation input.
5. No secrets in tool output; inputs that hold personal data are not logged.
6. Document each command and tool in `docs/INTERFACES.md` (name, inputs, output, example).

## Python example

```python
# app/core/convert.py
from dataclasses import dataclass, asdict

@dataclass(frozen=True)
class Result:
    value: float
    unit: str

def convert(amount: float, to_unit: str) -> Result:
    if to_unit not in {"cm", "in"}:
        raise ValueError(f"unknown unit {to_unit!r}")
    return Result(amount * (2.54 if to_unit == "cm" else 1 / 2.54), to_unit)
```

```python
# app/cli.py  ->  `python -m app.cli convert --amount 3 --to cm --json`
import argparse, json, sys
from dataclasses import asdict
from app.core.convert import convert

def main(argv=None) -> int:
    parser = argparse.ArgumentParser(prog="app")
    sub = parser.add_subparsers(dest="command", required=True)
    c = sub.add_parser("convert", help="convert a length")
    c.add_argument("--amount", type=float, required=True)
    c.add_argument("--to", dest="to_unit", required=True)
    parser.add_argument("--json", action="store_true")
    args = parser.parse_args(argv)
    try:
        data = asdict(convert(args.amount, args.to_unit))
        print(json.dumps({"success": True, "data": data, "error": None}))
        return 0
    except ValueError as exc:
        print(json.dumps({"success": False, "data": None, "error": str(exc)}))
        return 2

if __name__ == "__main__":
    sys.exit(main())
```

```python
# app/mcp_server.py  ->  register with:  claude mcp add app -- python -m app.mcp_server
from dataclasses import asdict
from mcp.server.fastmcp import FastMCP          # pip install "mcp"
from app.core.convert import convert

mcp = FastMCP("app")

@mcp.tool()
def convert_length(amount: float, to_unit: str) -> dict:
    """Convert a length in inches to centimetres ("cm") or centimetres to inches ("in")."""
    return asdict(convert(amount, to_unit))

if __name__ == "__main__":
    mcp.run()                                   # stdio transport
```

## TypeScript example

```ts
// src/mcp.ts  (npm i @modelcontextprotocol/sdk zod)
import { McpServer } from "@modelcontextprotocol/sdk/server/mcp.js";
import { StdioServerTransport } from "@modelcontextprotocol/sdk/server/stdio.js";
import { z } from "zod";
import { convert } from "./core/convert.js";

const server = new McpServer({ name: "app", version: "0.1.0" });
server.tool("convert_length", { amount: z.number(), toUnit: z.enum(["cm", "in"]) },
  async ({ amount, toUnit }) => ({ content: [{ type: "text", text: JSON.stringify(convert(amount, toUnit)) }] }));
await server.connect(new StdioServerTransport());
```

The CLI in TypeScript follows the same shape (commander or yargs, `--json`, the same envelope).

## Checks

- A test lists every feature in docs/LEDGER.md and fails if one has no CLI command or no MCP tool.
- `claude mcp add` the server in a scratch session and call one tool to check it loads.
- For HTTP apps, the same core functions also back the API routes; the API is not a fourth implementation.
