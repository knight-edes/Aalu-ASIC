
"""
Run from any directory.

Requires:
    Python 3
    SymbiYosys (SBY)
    Yosys
    Boolector for SMTBMC
    ABC for PDR

Production RTL is never modified.
"""

import argparse
import pathlib
import shutil
import subprocess
import sys
import hashlib



# --------------------------------------------------
# Project root
# --------------------------------------------------

root = pathlib.Path(__file__).resolve().parent.parent


# --------------------------------------------------
# Command-line arguments
# --------------------------------------------------

ap = argparse.ArgumentParser()

ap.add_argument(
    "--mode",
    choices=["bmc", "prove", "cover"],
    default="bmc",
)

ap.add_argument(
    "--depth",
    type=int,
    default=24,
)

ap.add_argument(
    "--module",
    default="all",
    choices=[
        "all",
        "fifo",
        "clkdiv",
        "edge",
        "toolkit",
        "engine",
        "imem", "irq", "pinmux", "regfile",
    ],
)

ap.add_argument(
    "--solver",
    default="boolector",
)

ap.add_argument(
    "--timeout",
    type=int,
    default=600,
    help="Timeout per module in seconds",
)

ap.add_argument(
    "--backend",
    choices=["smtbmc", "pdr"],
    default=None,
)

ap.add_argument("--engines", type=int, choices=range(1,5), default=2)
a = ap.parse_args()


# --------------------------------------------------
# Argument validation
# --------------------------------------------------

if a.backend is None:
    a.backend = "pdr" if a.mode == "prove" else "smtbmc"

if a.depth < 2:
    ap.error("depth must be >= 2")

if a.timeout < 1:
    ap.error("timeout must be >= 1")

if a.backend == "pdr" and a.mode != "prove":
    ap.error("PDR backend requires --mode prove")

if not shutil.which("sby"):
    sys.exit(
        "sby not on PATH; "
        "activate OSS CAD Suite or use WSL"
    )

if not shutil.which("yosys"):
    sys.exit("yosys not on PATH")


# --------------------------------------------------
# Select formal backend
# --------------------------------------------------

if a.backend == "pdr":
    engine = "abc pdr"
else:
    engine = f"smtbmc {a.solver}"


# --------------------------------------------------
# Module definitions
# --------------------------------------------------

names = [
    "fifo",
    "clkdiv",
    "edge",
    "toolkit",
    "engine",
    "imem", "irq", "pinmux", "regfile",
]

selected = (
    names if a.module == "all"
    else [a.module]
)


# --------------------------------------------------
# Report directory (latest run per module and mode)
# --------------------------------------------------

out = root / "reports" / "formal" / a.mode / a.module
out.mkdir(parents=True, exist_ok=True)
stage = out / "staged"
stage.mkdir(exist_ok=True)
# Do not retain a stale summary if this run fails during setup.
(out / "summary.txt").unlink(missing_ok=True)


# --------------------------------------------------
# Run configuration
# --------------------------------------------------

config = (
    f"Mode: {a.mode}\n"
    f"NUM_ENGINES: {a.engines}\n"
    f"Module: {a.module}\n"
    f"Backend: {a.backend}\n"
    f"Engine: {engine}\n"
    f"Depth: {a.depth}\n"
    f"Timeout: {a.timeout} seconds\n"
)

print(config)
print(f"Reports: {out}\n")

(out / "configuration.txt").write_text(
    config,
    encoding="utf-8",
)


# --------------------------------------------------
# Stage RTL and inject formal properties
# --------------------------------------------------

hashes = []

for n in (names[:5] if a.module == "engine" else selected):

    name = "aalu_" + n

    src = root / "src" / (name + ".v")
    props = root / "formal" / (name + ".vh")

    data = src.read_bytes()
    source = data.decode("utf-8")

    pos = source.rfind("endmodule")

    if pos < 0:
        sys.exit(f"No endmodule found in {src}")

    properties = props.read_text(
        encoding="utf-8"
    )

    staged_source = (
        source[:pos]
        + "\n`ifdef FORMAL\n"
        + properties
        + "\n`endif\n"
        + source[pos:]
    )

    (stage / (name + ".v")).write_text(
        staged_source,
        encoding="utf-8",
    )

    rtl_hash = hashlib.sha256(data).hexdigest()

    property_hash = hashlib.sha256(
        props.read_bytes()
    ).hexdigest()

    hashes.append(
        f"{name}.v  {rtl_hash}"
    )

    hashes.append(
        f"{name}.vh {property_hash}"
    )

    print(name, rtl_hash)

(out / "hashes.txt").write_text(
    "\n".join(hashes) + "\n",
    encoding="utf-8",
)


# --------------------------------------------------
# Formal verification
# --------------------------------------------------

results = []

for n in selected:

    top = "aalu_" + n

    if n == "engine":
        files = [
            "aalu_" + x + ".v"
            for x in names[:5]
        ]
    else:
        files = [top + ".v"]

    # PDR is unbounded; depth is not a proof bound.
    depth_option = (
        f"depth {a.depth}\n"
        if a.backend != "pdr"
        else ""
    )

    cfg = stage / (top + ".sby")

    cfg.write_text(
        f"[options]\n"
        f"mode {a.mode}\n"
        f"{depth_option}"
        f"timeout {a.timeout}\n"
        f"\n"
        f"[engines]\n"
        f"{engine}\n"
        f"\n"
        f"[script]\n"
        f"read_verilog -formal -sv "
        + " ".join(files)
        + "\n"
        + (f"chparam -set NUM_ENGINES {a.engines} {top}\n" if n in ("imem", "irq", "pinmux", "regfile") else "")
        + f"prep -top {top}\n"
        + ("setundef -anyseq\n" if a.backend == "pdr" else "")
        + "\n[files]\n"
        + "\n".join(files)
        + "\n",
        encoding="utf-8",
    )

    work = out / top
    log_path = out / (top + ".log")

    print(
        f"\nRunning {top} "
        f"with {engine}...",
        flush=True,
    )

    with log_path.open("w") as log:

        rc = subprocess.call(
            [
                "sby",
                "-f",
                "-d",
                str(work),
                cfg.name,
            ],
            cwd=stage,
            stdout=log,
            stderr=subprocess.STDOUT,
        )

    status_file = work / "status"

    status = (
        status_file.read_text().strip()
        if status_file.exists()
        else "ERROR"
    )

    verdict = (
        status.split()[0]
        if status
        else "ERROR"
    )

    result = (
        f"{top}: {status} (exit {rc})"
    )

    results.append(
        (verdict, rc, result)
    )

    print(result, flush=True)

    # Preserve completed results after every module.
    (out / "summary.txt").write_text(
        "\n".join(
            item[2] for item in results
        ) + "\n",
        encoding="utf-8",
    )


# --------------------------------------------------
# Final summary
# --------------------------------------------------

print("\nFormal verification summary")
print("-" * 50)

for _, _, result in results:
    print(result)

print(f"\nReports saved to:\n{out}")

success = all(
    verdict == "PASS" and rc == 0
    for verdict, rc, _ in results
)

sys.exit(0 if success else 1)
