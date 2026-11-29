---
name: rea-verify
description: Verify a rebuild against the original app it was studied from - capture the original's outputs on test cases, compare the rebuild with them, fix or record every difference. Use when the user wants to verify, compare, check or deepen verification of features, change the verification depth (full, staged, sampled, later, none), resume a partly done verification, or verify a project that was rebuilt earlier without verification.
---

# rea-verify: capture, compare, fix, record

Verification is the slowest part of a study and the part that makes a rebuild trustworthy. It can be done all at
once, in batches, sampled, or later, and it can be picked up again at any time. This skill runs it at the depth
the project chose (docs/STATUS.md, "Verification depth") or the depth the user asks for now.

## Depths

| Depth | What counts as "verified" | When to use |
|---|---|---|
| full | the feature matches on every case of the standard case set | the rebuild must stand in for the original |
| staged | as full, but batch by batch: a batch is verified before the next batch is built | default for rebuilds |
| sampled | the feature matches on N cases (say 3), chosen to hit its edge conditions | prototypes, quick confidence |
| later | nothing yet; features are built and marked "implemented" | building first, verifying in a later phase |
| none | no comparison | documentation-only studies |

Record the depth each feature was verified at in docs/LEDGER.md (`verified (full)`, `verified (sampled 3)`), so
deepening later is a plain list of what is left. Changing depth is a scope change: note it in docs/ANSWERS.md.

## Starting points

- **A project set up with rea-kit:** read CLAUDE.md, docs/STATUS.md and docs/LEDGER.md; pick the next features
  to verify (unverified, or verified at a lower depth than wanted).
- **A project rebuilt earlier without verification, or by someone else:** first make an inventory: which
  features exist, which tests exist, which captures of the original exist. Write or update docs/LEDGER.md from
  it, then continue as below. Never assume an untested feature is right.
- **Partial, in several sittings:** each request (a capture run for a group of features) is self-contained, so
  the work can stop after any request and resume later, on any machine, from docs/STATUS.md.

## The loop, per group of features

1. **Request.** Write cleanroom/requests/NNN-<topic>.md: the features, the cases, the exact steps on the
   original, which settings change and how each is restored, the outputs to save, and which machine runs it.
2. **Capture.** The observer (a separate session for VMs, devices and other machines) runs the request:
   - every case writes its own files (`<case>-NNN.txt` / `.json`, raw files in a `raw/` folder) and records
     the machine it ran on;
   - the inputs the original echoes back are checked against what was entered;
   - settings are checked against the baseline before and after every case;
   - free disk is checked before each case (pause below 5 GB);
   - a rerun skips cases whose files are complete.
3. **Commit the captures** before comparing, in their own commit, so a capture is never lost to a failed
   compare.
4. **Compare.** Fixture tests run the rebuild on the same cases and compare with the captures at the project's
   matching rule. Prefer calling the rebuild's CLI or core functions over driving its UI.
5. **Fix or record.** Fix mismatches from the evidence. Every remaining difference goes in docs/DIFFERENCES.md
   with its group and proof (see the fidelity policy in CLAUDE.md). Never loosen a test just to make it pass;
   every tolerance states the measured bound it comes from.
6. **Close.** Full test suite passes; LEDGER.md updated (feature, depth, request); STATUS.md updated; commit.

## Running it efficiently

- Compare one finished request while the next is being captured; capture and compare are independent.
- Do the compare in a separate git worktree and merge when the suite passes; the main checkout stays usable.
- Group features that share a screen or setting into one request, to save set-up and restore time.
- Report briefly during long runs: case starts, problems and the end.
- Sampled first, full later is a good path for large apps: it finds most rule differences early.

## A comparison test, generic shape

```python
# tests/test_fixtures_<area>_<request>.py
import json, pathlib, pytest
from app.core import feature_x          # the rebuild's core function, also behind the CLI and MCP tool

CAPTURES = pathlib.Path("cleanroom/fixtures/<area>")
CASES = sorted(p.stem.removesuffix("-NNN") for p in CAPTURES.glob("*-NNN.json"))

@pytest.mark.parametrize("case", CASES)
def test_feature_x_matches_original(case):
    captured = json.loads((CAPTURES / f"{case}-NNN.json").read_text())
    ours = feature_x(**captured["inputs"])
    assert ours == captured["output"], f"{case}: see docs/DIFFERENCES.md before changing this test"
```

When the project has two modes (match the original / corrected), fixture tests run in "match the original" mode,
and each corrected error has its own test that shows both values.
