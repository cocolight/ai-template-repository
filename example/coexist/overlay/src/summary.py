"""按日期列分组、对金额列求和。baseline 模块的参考实现。"""

import csv


def summarize(path, date_col="date", amount_col="amount"):
    """把 CSV 读成 {日期: 金额合计}。

    path 为 UTF-8 编码的 CSV 文件路径；列名不存在时抛 KeyError，文件为空时抛 ValueError。
    """
    totals = {}
    with open(path, encoding="utf-8", newline="") as fh:
        reader = csv.DictReader(fh)
        if reader.fieldnames is None:
            raise ValueError("文件没有表头：%s" % path)
        for col in (date_col, amount_col):
            if col not in reader.fieldnames:
                raise KeyError("缺少列：%s" % col)
        for row in reader:
            key = row[date_col]
            totals[key] = totals.get(key, 0.0) + float(row[amount_col])
    return totals
