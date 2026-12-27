"""Boundary tests for the actual compiler compatibility gate."""
import unittest
from check_toolchain import supported


class CompilerFloor(unittest.TestCase):
    def test_versions_below_floor(self):
        for version in ["moonc v0.10.9+abc", "moonc v1.0.0-rc2+abc", "1.0.0-beta3", "unknown", "1.0.0-rc3dev"]:
            with self.subTest(version=version):
                self.assertFalse(supported(version))

    def test_supported_versions(self):
        for version in ["moonc v1.0.0-rc3+59b6157b9 (2026-12-18)", "1.0.0-rc10", "1.0.0", "1.0.1", "1.1.0", "2.0.0"]:
            with self.subTest(version=version):
                self.assertTrue(supported(version))


if __name__ == "__main__":
    unittest.main()
