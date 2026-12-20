import configparser
import subprocess
import unittest
from pathlib import Path
from tempfile import TemporaryDirectory
from unittest.mock import patch
from smart_qa_select import classify, changed_paths
from import_cache import fingerprint, key, verify


class ReportImportTests(unittest.TestCase):
    def test_tracked_qa_csvs_are_not_translation_resources(self):
        root = Path(__file__).resolve().parents[2]
        tracked = set(subprocess.check_output(
            ["git", "-C", str(root), "ls-files", "-z", "--", "docs/qa"], text=True
        ).split("\0"))
        for name in sorted(tracked):
            if not name.endswith(".csv"):
                continue
            if any((folder / ".gdignore").as_posix() in tracked for folder in Path(name).parents):
                continue
            with self.subTest(report=name):
                meta = name + ".import"
                self.assertIn(meta, tracked, "Set the CSV importer to Keep File or isolate the report folder")
                config = configparser.ConfigParser(interpolation=None)
                config.read(root / meta, encoding="utf-8")
                self.assertEqual(config.get("remap", "importer", fallback=""), '"keep"')


class ForgeTests(unittest.TestCase):
    def test_import_inputs(self):
        base = b"blob a\tassets/hero.png\0"
        for file in (b"project.godot", b"assets/hero.png.import", b"addons/x.gd",
                     b"scripts/ci/install_godot_linux.sh", b"materials/a.tres"):
            self.assertNotEqual(key(base), key(base + b"blob b\t" + file))
        for file in (b"scripts/battle/battle.gd", b"docs/forge/board.json", b"CHANGELOG.md"):
            self.assertEqual(key(base), key(base + b"blob c\t" + file))

    def test_restore_rejects_partial_and_wrong_content(self):
        with TemporaryDirectory() as directory:
            root = Path(directory) / "imported"
            stamp = root.with_suffix(".sha256")
            for hit in (False, True):
                root.mkdir()
                resource = root / "hero.ctex"
                resource.write_bytes(b"asset")
                stamp.write_text(fingerprint(root))
                self.assertTrue(verify(root, stamp, True))
                if hit:
                    resource.write_bytes(b"other")
                self.assertFalse(verify(root, stamp, hit))
                self.assertFalse(root.exists())

    def test_mixed_scope_does_not_drop_visual(self):
        files = ["scripts/ui/hud_visual_v2.gd", "resources/cards/example.tres"]
        for paths in (files, files[::-1]):
            self.assertEqual(classify(paths)["mode"], "visual")
            self.assertIn("reward-upgrade", classify(paths)["scenes"])

    def test_tooling_cannot_mask_runtime_or_unknown_paths(self):
        files = ["tools/dark_forge/context.py", "docs/forge/board.json"]
        self.assertEqual(classify(files)["mode"], "docs")
        self.assertEqual(classify(files, "visual")["mode"], "visual")
        for extra, mode in (("scripts/core/run_save_service.gd", "release"),
                            ("tools/dark_forge/performance.py", "visual"),
                            ("assets/ui/hud.png", "visual")):
            self.assertEqual(classify(files + [extra])["mode"], mode)

    @patch("smart_qa_select.subprocess.check_output")
    def test_diff_failure_or_rename_keeps_release_checks(self, git):
        git.side_effect = subprocess.CalledProcessError(1, "git")
        self.assertEqual(classify(changed_paths("missing", "HEAD"))["mode"], "release")
        git.side_effect = None
        git.return_value = b"scripts/core/run_save_service.gd\0docs/example\nfile.md\0"
        paths = changed_paths("old", "new")
        self.assertIn("--no-renames", git.call_args.args[0])
        self.assertEqual(len(paths), 2)
        self.assertEqual(classify(paths)["mode"], "release")


class SelectorTests(unittest.TestCase):
    def test_qa_csv_changes_run_godot(self):
        for name in ("docs/qa/summary.csv", "docs/qa/summary.csv.import"):
            self.assertEqual(classify([name])["mode"], "fast")
            self.assertEqual(classify([name, "scripts/table/table.gd"])["mode"], "visual")

    def test_posthouse_capture_and_preview_require_release(self):
        for path in ("scripts/dev/posthouse_capture.gd", "scripts/dev/posthouse_route_smoke.gd", "scenes/dev/posthouse_playtest.tscn"):
            self.assertEqual(classify([path])["mode"], "release")

    def test_travel_requires_release(self):
        for path in ("scripts/travel/travel_catalog.gd", "scenes/travel/travel_transition.tscn", "scripts/core/scene_router.gd"):
            self.assertEqual(classify([path])["mode"], "release")

    def test_final_five_requires_full_release(self):
        for path in ("scripts/event/final_five_events.gd", "scripts/dev/final_five_capture.gd", "scripts/dev/pack_final_five_assets.gd", "assets/pixel/events/final_five/banner_seamstress/event.webp", "assets/pixel/events/final_five/manifest.json"):
            self.assertEqual(classify([path])["mode"], "release")

    def test_jack_event_requires_complete_native_release(self):
        self.assertEqual(classify(["resources/cards/jack.tres"])["mode"], "release")
        self.assertEqual(classify(["scripts/dev/jack_event_capture.gd"])["mode"], "release")

    def test_docs_do_not_boot_godot(self):
        self.assertEqual(classify(["docs/HANDOFF.md", "CHANGELOG.md"])["mode"], "docs")
        self.assertEqual(classify(["docs/HANDOFF.md"])["tests"], [])

    def test_qa_report_names_do_not_trigger_release(self):
        reports = [
            "docs/qa/travel_batch03_review/README.md",
            "docs/qa/living_arenas_v5/README.md",
            "docs/qa/posthouse/README.md",
            "docs/qa/enemy_visual_review.md",
        ]
        self.assertEqual(classify(reports)["mode"], "docs")
        table_change = ["scripts/table/table.gd"]
        self.assertEqual(classify(reports + table_change), classify(table_change))
        self.assertEqual(classify(reports, "release")["mode"], "release")

    def test_travel_and_other_release_fixtures_still_trigger_release(self):
        for path in (
            "docs/qa/travel_batch03_review/source_hashes.json",
            "assets/pixel/travel/batch_03/scene_01_black_altar/props/altar.webp",
            "scripts/travel/travel_catalog.gd",
        ):
            self.assertEqual(classify(["docs/qa/travel_batch03_review/README.md", path])["mode"], "release")

    def test_card_art_requires_native_and_visual(self):
        plan = classify(["assets/pixel/card_unification_v1/run/a.webp"])
        self.assertEqual(plan["mode"], "visual")
        self.assertIn("card-gallery", plan["scenes"])
        self.assertIn("cards", plan["tests"])

    def test_qa_hub_only(self):
        plan = classify(["scripts/dev/qa_hub.gd", "scenes/dev/qa_hub.tscn"])
        self.assertEqual(plan["tests"], ["qa-hub"])
        self.assertEqual(plan["scenes"], ["qa-hub"])

    def test_deep_battle_run_core_suite(self):
        plan = classify(["scripts/battle/battle.gd"])
        self.assertEqual(len(plan["tests"]), 7)
        self.assertEqual(plan["mode"], "visual")
        self.assertIn("firing-square-break", plan["scenes"])
        self.assertIn("firing-square-crossfire", plan["scenes"])

    def test_crossfire_resource_triggers_two_real_screenshots(self):
        plan = classify(["resources/encounters/firing_square.tres"])
        self.assertEqual(plan["mode"], "visual")
        self.assertIn("firing-square-break", plan["scenes"])
        self.assertIn("firing-square-crossfire", plan["scenes"])

    def test_unknown_change_cannot_escape_qa(self):
        plan = classify(["some/unclassified/thing.foo"])
        self.assertEqual(plan["mode"], "visual")
        self.assertEqual(len(plan["tests"]), 8)

    def test_release_is_always_full(self):
        plan = classify(["docs/ROADMAP.md"], "release")
        self.assertEqual(len(plan["tests"]), 8)
        self.assertEqual(len(plan["scenes"]), 10)

    def test_living_arenas_requires_full_release(self):
        for path in ("scripts/battle/living_arena_profile.gd", "shaders/living_arena.gdshader", "scripts/dev/living_arenas_capture.gd"):
            self.assertEqual(classify([path])["mode"], "release")

    def test_enemy_visual_polish_requires_full_release(self):
        for path in ("assets/pixel/units/enemy_visual_polish/bone_warden.webp.b64", "scenes/dev/enemy_visual_review.tscn"):
            self.assertEqual(classify([path])["mode"], "release")

    def test_explicit_fast_skips_render(self):
        plan = classify(["assets/pixel/new_card.webp"], "fast")
        self.assertEqual(plan["mode"], "fast")
        self.assertFalse(plan["scenes"])

    def test_gut_unit_tests_are_fast_without_extra_screenshots(self):
        plan = classify(["tests/unit/test_battle_unit.gd"])
        self.assertEqual(plan["mode"], "fast")
        self.assertEqual(plan["scenes"], [])
        self.assertEqual(len(plan["tests"]), 8)

    def test_fate_spread_changes_capture_four_and_eight_card_states(self):
        plan = classify(["scripts/table/fate_spread_overlay.gd"])
        self.assertEqual(plan["mode"], "visual")
        self.assertIn("fate-spread-four", plan["scenes"])
        self.assertIn("fate-spread-eight", plan["scenes"])

    def test_visual_audit_fixture_requires_release_matrix(self):
        plan = classify(["scripts/dev/visual_polish_matrix.gd"])
        self.assertEqual(plan["mode"], "release")
        self.assertIn("battle", plan["tests"])
        self.assertIn("firing-square-crossfire", plan["scenes"])

    def test_ui_is_visual(self):
        plan = classify(["scripts/ui/card_ds3_skin.gd"])
        self.assertEqual(plan["mode"], "visual")
        self.assertIn("reward-upgrade", plan["scenes"])

    def test_reward_layout_gets_real_native_screenshot(self):
        plan = classify(["scripts/reward/reward.gd"])
        self.assertEqual(plan["mode"], "visual")
        self.assertIn("reward-upgrade", plan["scenes"])

if __name__ == "__main__":
    unittest.main()
