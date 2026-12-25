"""Append a verified cloud-size run to COST.md from the output of cloud-size.sh."""

import re
import sys
from pathlib import Path


def section(log: str, location: str) -> str:
    if not all(line in log.splitlines() for line in ("200000 100000", "4294967296")) or "qwen2.5:3b" not in log:
        raise ValueError("Missing CPU, RAM or model verification")
    cold = re.findall(r"Cold start to /v1/models \(seconds\): (\d+)", log)
    rows = re.findall(r"^\| ([14]) \| ([\d.]+) \| ([\d.]+) \| ([\d.]+) \| ([\d.]+) \|$", log, re.M)
    if len(cold) != 1 or [row[0] for row in rows] != ["1", "4"]:
        raise ValueError("Expected one complete cloud-size run")
    lines = [
        f"### Part 2 measurement — {location}",
        "",
        f"qwen2.5:3b on 2 vCPU and 4 GiB reached /v1/models after {cold[0]} seconds.",
        "",
        "| Parallel requests | Part 1 tokens/s | Limited tokens/s | Median TTFT (s) | Worst TTFT (s) | USD/1M |",
        "|---:|---:|---:|---:|---:|---:|",
    ]
    for level, median, worst, speed, cost in rows:
        baseline = {"1": "4.9", "4": "5.3"}[level]
        if float(cost) <= 0 or abs(60 / float(cost) - float(speed)) > 0.1:
            raise ValueError("Check the benchmark rate and cost")
        lines.append(f"| {level} | {baseline} | {speed} | {median} | {worst} | {cost} |")
    return "\n".join(lines)


if __name__ == "__main__":
    path = Path("COST.md")
    report = section(Path(sys.argv[1]).read_text(), sys.argv[2])
    if report.splitlines()[0] in path.read_text():
        raise SystemExit("A comparison already exists for this location")
    with path.open("a") as stream:
        stream.write("\n" + report + "\n")
    print(report)
