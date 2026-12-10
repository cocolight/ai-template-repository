"""vibe 阶段的模块：还在试方向，没有规格。

刻意保留硬编码与缺失的边界处理 —— 它们是后续提炼规格时「非目标」的来源。
"""

import csv


def parse(path):
    rows = []
    with open(path, encoding="utf-8") as fh:
        reader = csv.reader(fh, delimiter=",")
        next(reader)  # 跳过表头，列序写死为 date,value
        for r in reader:
            rows.append((r[0], float(r[1])))
    return rows
