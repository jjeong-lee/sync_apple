from pathlib import Path
import re
import unittest


PROJECT_ROOT = Path(__file__).resolve().parents[1]
DOCKERFILES = (
    PROJECT_ROOT / "backend/Dockerfile",
    PROJECT_ROOT / "frontend/Dockerfile",
    PROJECT_ROOT / "infra/postgres/Dockerfile",
)
USER_INSTRUCTION = re.compile(r"^USER\s+([^\s#]+)", re.MULTILINE)


class DockerfileNonRootUserTests(unittest.TestCase):
    def test_each_scanned_runtime_image_runs_as_a_non_root_user(self) -> None:
        for dockerfile in DOCKERFILES:
            with self.subTest(dockerfile=dockerfile.relative_to(PROJECT_ROOT)):
                users = USER_INSTRUCTION.findall(dockerfile.read_text())
                self.assertTrue(users, "Dockerfile must declare a USER instruction")
                self.assertNotEqual(users[-1].lower(), "root")
                self.assertNotEqual(users[-1], "0")


if __name__ == "__main__":
    unittest.main()
