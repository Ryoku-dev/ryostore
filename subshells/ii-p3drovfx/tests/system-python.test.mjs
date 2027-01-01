// Ryoku ships no Python environment of the maker's: without a library, the person is told which one.
import assert from "node:assert/strict"
import { execFileSync } from "node:child_process"

const scripts = new URL("../data/scripts/", import.meta.url).pathname
const run = (code, ...args) => execFileSync("python3", ["-I", "-c", `import sys
class Missing:
    def find_spec(self, name, path=None, target=None):
        if name.split(".")[0] in ("PIL", "mutagen"): raise ImportError(name)
sys.meta_path.insert(0, Missing())
${code}`, ...args], { encoding: "utf8" })

const compress = run(`import runpy
try: runpy.run_path(sys.argv[1], run_name="__main__")
except SystemExit: pass`, scripts + "images/compress_image.py")
assert.match(JSON.parse(compress).error, /python-pillow/)

const scan = run(`sys.path.insert(0, sys.argv[1]); import media.library_index as m
from pathlib import Path
for r in m.scan([Path("/nonexistent")], request_id="r", folder=True, cache_dir=Path("/nonexistent/c")): print(r["event"], r.get("message", r.get("payload", "")))`, scripts)
assert.match(scan, /failed .*python-mutagen/)
