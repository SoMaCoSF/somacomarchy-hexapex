#!/usr/bin/env python3
# Ghost Catalog: SOM-DOC-11163 | somacomarchy.hexapex | SoMaCoSF
"""The hexapex suite: the contract validates, the verbs answer,
the standup classifies. Runs against fixture HOME state only —
never the operator's real state dir."""

import importlib.util
import json
import os
import subprocess
import sys
import tempfile
import unittest

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
BIN = os.path.join(ROOT, "bin")
sys.path.insert(0, BIN)


def load_verb(name):
    spec = importlib.util.spec_from_file_location(
        name.replace("-", "_"), os.path.join(BIN, name))
    mod = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(mod)
    return mod


import hexapex_common as hc  # noqa: E402


def run_verb(name, *args, env_extra=None):
    env = dict(os.environ)
    if env_extra:
        env.update(env_extra)
    out = subprocess.run([os.path.join(BIN, name), *args],
                         capture_output=True, text=True, env=env,
                         timeout=60)
    return out


class FixtureHome(unittest.TestCase):
    def setUp(self):
        self.tmp = tempfile.mkdtemp(prefix="hexapex-test-")
        self.env = {"XDG_STATE_HOME": self.tmp,
                    "HOME": self.tmp}
        # state verbs resolve STATE_DIR at import; run them as
        # subprocesses under the fixture env instead.
        self.state_dir = os.path.join(
            self.tmp, "omarchy", "somacomarchy-hexapex")


class TestContract(unittest.TestCase):
    def test_canonical_contract_is_sound(self):
        data, _raw = hc.load_content()
        self.assertEqual(hc.validate(data), [])

    def test_facts_and_reach(self):
        facts = hc.content_facts()
        self.assertEqual(facts["contract"], "hexapex.content/1")
        self.assertEqual(facts["root"], "stack")
        self.assertGreaterEqual(facts["elements"], 30)
        self.assertIn("multiplexer", facts["sampleGloss"])

    def test_validator_catches_a_dead_direction(self):
        data, _raw = hc.load_content()
        broken = json.loads(json.dumps(data))
        broken["elements"][0]["children"] = ["nowhere"]
        problems = hc.validate(broken)
        self.assertTrue(any("nowhere" in p for p in problems))

    def test_version_compare(self):
        self.assertEqual(hc.compare_versions("0.1.0", "0.2.0"), "available")
        self.assertEqual(hc.compare_versions("0.2.0", "0.1.0"), "ahead")
        self.assertEqual(hc.compare_versions("0.1.0", "0.1.0"), "current")
        self.assertEqual(hc.compare_versions("0.1", "0.1.0"), "current")


class TestVerbs(FixtureHome):
    def test_probe_shape(self):
        out = run_verb("hexapex-probe", env_extra=self.env)
        self.assertEqual(out.returncode, 0, out.stderr)
        obj = json.loads(out.stdout)
        self.assertEqual(obj["plugin"], "somacomarchy.hexapex")
        self.assertTrue(obj["content"]["valid"])
        self.assertEqual(obj["content"]["elements"],
                         hc.content_facts()["elements"])
        # the first probe fires the launch standup (11143)
        self.assertIsNotNone(obj.get("standup"))
        self.assertEqual(obj["standup"]["schema"],
                         "somacomarchy.standup/1")

    def test_state_roundtrip(self):
        out = run_verb("hexapex-state", "set", "path",
                       "stack/compute/rex", env_extra=self.env)
        state = json.loads(out.stdout)
        self.assertEqual(state["path"], ["stack", "compute", "rex"])
        out = run_verb("hexapex-state", "get", env_extra=self.env)
        self.assertEqual(json.loads(out.stdout)["path"],
                         ["stack", "compute", "rex"])

    def test_standup_verdicts(self):
        run_verb("hexapex-standup", "fire", "test", env_extra=self.env)
        out = run_verb("hexapex-standup", "fire", "test",
                       env_extra=self.env)
        stmt = json.loads(out.stdout)
        verdicts = {c["element"]: c["verdict"] for c in stmt["checks"]}
        self.assertEqual(verdicts["content"], "restored")
        self.assertEqual(verdicts["elements"], "restored")
        self.assertLessEqual(len(stmt["summary"]), 160)

    def test_update_check_with_local_upstream(self):
        # point the primary source at this tree's own manifest:
        # installed == upstream -> current, honestly reached.
        url = "file://" + os.path.join(ROOT, "manifest.json")
        out = run_verb("hexapex-update-check",
                       env_extra={**self.env,
                                  "HEXAPEX_PLUGIN_RAW_URL": url})
        self.assertEqual(out.returncode, 0, out.stderr)
        obj = json.loads(out.stdout)
        self.assertEqual(obj["contract"], 1)
        self.assertEqual(obj["state"], "current")
        self.assertTrue(obj["components"][0]["checked"])

    def test_update_check_content_drift_is_available(self):
        # same version upstream, different contract records:
        # this plugin's release IS its content -> available.
        import shutil
        fixture = os.path.join(self.tmp, "upstream")
        os.makedirs(os.path.join(fixture, "content"))
        shutil.copy(os.path.join(ROOT, "manifest.json"),
                    os.path.join(fixture, "manifest.json"))
        data, _raw = hc.load_content()
        mutated = json.loads(json.dumps(data))
        for el in mutated["elements"]:
            if el["id"] == "rex":
                el["gloss"] = el["gloss"].replace("terminal", "session")
        with open(os.path.join(fixture, "content",
                               "hexapex-content.json"), "w") as fh:
            json.dump(mutated, fh)
        url = "file://" + os.path.join(fixture, "manifest.json")
        out = run_verb("hexapex-update-check",
                       env_extra={**self.env,
                                  "HEXAPEX_PLUGIN_RAW_URL": url})
        self.assertEqual(out.returncode, 0, out.stderr)
        obj = json.loads(out.stdout)
        self.assertEqual(obj["state"], "available")
        self.assertIn("content records changed",
                      obj["components"][0]["reason"])

    def test_update_check_unreachable_is_unknown_not_crash(self):
        # run from a git-less copy of the tree: the primary
        # fetch fails AND the pin fallback cannot run, so the
        # honest state is unknown with the reason stated.
        import shutil
        tree = os.path.join(self.tmp, "nogit")
        shutil.copytree(os.path.join(ROOT, "bin"),
                        os.path.join(tree, "bin"))
        shutil.copy(os.path.join(ROOT, "manifest.json"),
                    os.path.join(tree, "manifest.json"))
        shutil.copytree(os.path.join(ROOT, "content"),
                        os.path.join(tree, "content"))
        env = dict(os.environ)
        env.update({**self.env,
                    "HEXAPEX_PLUGIN_RAW_URL":
                    "file:///nonexistent/manifest.json"})
        out = subprocess.run(
            [os.path.join(tree, "bin", "hexapex-update-check")],
            capture_output=True, text=True, env=env, timeout=60)
        self.assertEqual(out.returncode, 0, out.stderr)
        obj = json.loads(out.stdout)
        self.assertEqual(obj["state"], "unknown")
        self.assertTrue(obj["components"][0]["reason"])


if __name__ == "__main__":
    unittest.main()
