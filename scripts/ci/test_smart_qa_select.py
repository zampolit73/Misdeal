import unittest
from smart_qa_select import classify

class SelectorTests(unittest.TestCase):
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
