"""Simple local deployment for the Jenkins pipeline (Lab 10, Part 4, Step 3).

Copies the application into a release folder outside the Jenkins workspace,
points a "current" folder at the newest release, and runs a smoke test on
the deployed copy. The deploy folder is outside the workspace so cleanWs()
does not remove it.

Environment variables:
    DEPLOY_DIR    target folder (default: ~/jenkins_deploy/jenkins_project)
    BUILD_NUMBER  set by Jenkins; "local" when run by hand
"""
import importlib.util
import os
import shutil
import sys
from datetime import datetime
from pathlib import Path

FILES_TO_DEPLOY = ["app.py", "requirements.txt"]
EXPECTED = "Hello, World from Zeina Sleiman!"


def deploy(source_dir, deploy_dir, build_number):
    release_dir = deploy_dir / "releases" / f"build-{build_number}"
    current_dir = deploy_dir / "current"

    if release_dir.exists():
        shutil.rmtree(release_dir)
    release_dir.mkdir(parents=True)

    for name in FILES_TO_DEPLOY:
        shutil.copy2(source_dir / name, release_dir / name)
        print(f"  copied {name} -> {release_dir}")

    (release_dir / "VERSION.txt").write_text(
        f"build: {build_number}\n"
        f"deployed: {datetime.now().isoformat(timespec='seconds')}\n"
    )

    if current_dir.exists():
        shutil.rmtree(current_dir)
    shutil.copytree(release_dir, current_dir)
    print(f"  current -> build-{build_number}")
    return current_dir


def smoke_test(app_dir):
    sys.dont_write_bytecode = True  # keep __pycache__ out of the deploy folder
    spec = importlib.util.spec_from_file_location("deployed_app",
                                                  app_dir / "app.py")
    module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    result = module.greet("World")
    print(f"  smoke test: greet('World') -> {result!r}")
    return result == EXPECTED


def main():
    source_dir = Path(__file__).resolve().parent
    default_dir = Path.home() / "jenkins_deploy" / "jenkins_project"
    deploy_dir = Path(os.environ.get("DEPLOY_DIR", default_dir))
    build_number = os.environ.get("BUILD_NUMBER", "local")

    print(f"Deploying build {build_number} to {deploy_dir}")
    current_dir = deploy(source_dir, deploy_dir, build_number)

    if not smoke_test(current_dir):
        print("Deployment FAILED: smoke test did not pass")
        return 1
    print("Deployment succeeded")
    return 0


if __name__ == "__main__":
    sys.exit(main())
