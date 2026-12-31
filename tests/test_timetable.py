"""Independent rules and package checks. Run from the repository root."""
import io
import json
from pathlib import Path
import sys
import unittest
from zipfile import ZipFile

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / 'src'))
from build import make
from timetable import shifts, simulate, verify


class Timetables(unittest.TestCase):
    def test_all_twelve_shifts_and_exported_routes(self):
        text = (ROOT / 'src/shifts.ms').read_text()
        exported = [json.loads(line.removeprefix('shifts.push '))
                    for line in text.splitlines() if line.startswith('shifts.push ')]
        self.assertEqual(len(exported), 12)
        self.assertEqual(exported, json.loads(json.dumps(shifts)))
        for shift in shifts:
            with self.subTest(name=shift['title']):
                self.assertGreater(verify(shift), 0)
                self.assertEqual(sum(map(len, shift['routes'])), shift['par'])

    def test_every_prefix_conserves_passengers(self):
        for shift in shifts:
            for i in range(1, shift['fleet'] + 1):
                for bell in range(1, shift['beats'] + 1):
                    routes = [r[:bell] for r in shift['routes'][:i]]
                    delivered, waiting, loads = simulate(shift, routes)
                    self.assertEqual(delivered + sum(waiting) + sum(loads),
                                     sum(shift['riders']))
                    self.assertTrue(all(x >= 0 for x in waiting))
                    self.assertTrue(all(0 <= x <= shift['cap'] for x in loads))

    def test_first_arrival_wins_a_tie(self):
        delivered, waiting, loads = simulate(shifts[1], [[1], [1]])
        self.assertEqual((delivered, loads, waiting[1]), (0, [1, 0], 0))

    def test_signal_is_checked_on_each_crossing(self):
        self.assertEqual(simulate(shifts[4], [[1], [2, 3, 2, 0]])[0], 3)
        with self.assertRaisesRegex(AssertionError, 'closed'):
            simulate(shifts[4], [[1, 0], [2, 3, 2, 0]])

    def test_finale_needs_two_timely_crossings(self):
        finale = shifts[-1]
        self.assertEqual(simulate(finale, finale['routes'])[0], 8)
        with self.assertRaisesRegex(AssertionError, 'closed'):
            simulate(finale, [[1, 2, 3, 4, 0], [4, 5, 4, 0], [8, 8, 8, 8, 7, 8, 0]])

    def test_workshop_0121_has_a_different_solution(self):
        custom = dict(shifts[0], riders=[0, 2, 1])
        self.assertEqual(simulate(custom, custom['routes'])[0], 2)
        self.assertEqual(simulate(custom, [[1, 0, 2, 0]])[0], 3)
        self.assertEqual(shifts[0]['riders'], [0, 1, 1])

    def test_no_teleportation(self):
        with self.assertRaises(AssertionError):
            simulate(shifts[1], [[2, 0]])

    def test_distribution_matches_source(self):
        files = make()
        with ZipFile(io.BytesIO((ROOT / 'dist/LastTramLoop.zip').read_bytes())) as game:
            self.assertIsNone(game.testzip())
            self.assertEqual(set(game.namelist()), set(files))
            for name, content in files.items():
                self.assertTrue(game.read(name) == content, name)
                self.assertTrue((ROOT / 'dist' / name).read_bytes() == content, name)
        self.assertIn(b'Kenney', files['licenses.txt'])
        self.assertNotIn(b'QA|', files['assets.bin'])


if __name__ == '__main__':
    unittest.main()
