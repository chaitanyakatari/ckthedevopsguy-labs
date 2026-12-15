import unittest

from app import add_note


class TestApp(unittest.TestCase):
    def test_add_note(self):
        self.assertEqual(add_note([], "buy milk"), ["buy milk"])
