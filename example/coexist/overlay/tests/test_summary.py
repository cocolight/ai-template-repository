"""summary 模块的验收测试：一条用例对应规格 AC-n。"""

import sys
import unittest
from pathlib import Path
from tempfile import TemporaryDirectory

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "src"))

from summary import summarize  # noqa: E402


class SummaryTest(unittest.TestCase):
    def setUp(self):
        self._tmp = TemporaryDirectory()
        self.tmp = Path(self._tmp.name)

    def tearDown(self):
        self._tmp.cleanup()

    def write(self, text):
        f = self.tmp / "in.csv"
        f.write_text(text, encoding="utf-8")
        return f

    def test_groups_by_date_and_sums_amount(self):
        f = self.write("date,amount\n2026-12-01,10\n2026-12-01,5\n2026-12-02,7\n")
        self.assertEqual(
            summarize(f), {"2026-12-01": 15.0, "2026-12-02": 7.0}
        )

    def test_header_only_returns_empty_dict(self):
        f = self.write("date,amount\n")
        self.assertEqual(summarize(f), {})

    def test_missing_column_raises_key_error(self):
        f = self.write("day,amount\n2026-12-01,1\n")
        with self.assertRaises(KeyError):
            summarize(f)

    def test_empty_file_raises_value_error(self):
        f = self.write("")
        with self.assertRaises(ValueError):
            summarize(f)

    def test_custom_column_names(self):
        f = self.write("day,value\n2026-12-01,3\n")
        self.assertEqual(summarize(f, "day", "value"), {"2026-12-01": 3.0})


if __name__ == "__main__":
    unittest.main()
