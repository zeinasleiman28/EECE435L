# Lab 10 – Jenkins CI/CD Pipeline for a Python Project

Folder: [jenkins_project](jenkins_project/)

A small Python app (`greet()`) with a Jenkins pipeline that sets up a virtual environment, lints, tests, measures coverage, runs a security scan, and deploys locally.

| File | Content |
|---|---|
| `jenkins_project/app.py` | `greet(name)` returns `Hello, <name> from Zeina Sleiman!` |
| `jenkins_project/tests/test_app.py` | unittest test for `greet()`, run with pytest |
| `jenkins_project/requirements.txt` | flake8, pytest, coverage, bandit |
| `jenkins_project/Jenkinsfile_Zeina_Sleiman` | The pipeline: Setup, Lint, Test, Coverage, Security Scan, Deploy |
| `jenkins_project/.coveragerc` | coverage.py settings (source, omitted files, excluded lines) |
| `jenkins_project/deploy.py` | Local deployment script with a smoke test |

## Jenkins job configuration
1. **New Item** → name `Python-CI-CD` → type **Pipeline**.
2. **Pipeline** section → Definition: **Pipeline script from SCM**.
3. SCM: **Git**, Repository URL: `https://github.com/zeinasleiman28/EECE435L.git`
4. Branch Specifier: `*/main`
5. **Script Path**: `Lab10/jenkins_project/Jenkinsfile_Zeina_Sleiman`
6. **Save** → **Build Now**.

The Jenkinsfile finds the project folder by itself. It uses the repo root if `app.py` is there, and `Lab10/jenkins_project` if it is not. So it also works if `jenkins_project` is pushed as its own repository (then set Script Path to `Jenkinsfile_Zeina_Sleiman`).

Required plugins: Git, Pipeline, SSH Agent, Workspace Cleanup (for `cleanWs()`). Git, Pipeline and Workspace Cleanup are in the "suggested plugins" set.

> On Windows, `python` must be on the PATH of the account that runs Jenkins. If Jenkins runs as a Windows service (LocalSystem), it does not see a Python installed for your user only. Start Jenkins with `java -jar jenkins.war` from your own terminal, or change the service to log on as your user.

## Run the same steps by hand
```
cd Lab10/jenkins_project
python -m venv venv
venv\Scripts\python -m pip install -r requirements.txt
venv\Scripts\python -m flake8 app.py deploy.py tests
venv\Scripts\python -m pytest -v
venv\Scripts\python -m coverage run -m pytest
venv\Scripts\python -m coverage report -m --fail-under=80
venv\Scripts\python -m bandit -r . -x ./venv,./tests --severity-level medium
venv\Scripts\python deploy.py
```

## Report: changes made to the pipeline (Part 4)

### 1. Coverage stage (Step 1)
- Runs the tests under coverage.py: `coverage run -m pytest`.
- Prints the report in the console with the missing lines: `coverage report -m --fail-under=80`. The build fails if coverage is under 80%.
- Makes an HTML report (`coverage_html/`) and an XML report (`coverage.xml`), and keeps them as build artifacts with `archiveArtifacts`. `cleanWs()` deletes the workspace after the build, so the artifacts are the only copy that stays.
- `.coveragerc` measures only the application code. It omits `venv/`, `tests/` and `deploy.py`, and it excludes the `if __name__ == "__main__":` block, which tests never run.
- Result: `app.py` 2 statements, 0 missed, **100%**.

### 2. Security Scan stage (Step 2)
- Runs bandit on all project code except `venv/` and `tests/`. Bandit flags every `assert` in test files as B101, which is normal for tests.
- Writes `bandit_report.txt` and `bandit_report.json` with `--exit-zero` and keeps them as build artifacts.
- Then runs bandit again as a gate with `--severity-level medium`. The build fails on any Medium or High issue. Low issues are only reported.
- Result: **No issues identified** (61 lines scanned).
- I checked that the gate works. A test file with `subprocess.call(input(), shell=True)` (B602, High) and `eval(input())` (B307, Medium) made bandit exit with code 1.

### 3. Deploy stage (Step 3)
- The placeholder `echo` is replaced by `deploy.py`, a simple local deployment:
  - copies `app.py` and `requirements.txt` to `~/jenkins_deploy/jenkins_project/releases/build-<BUILD_NUMBER>/` with a `VERSION.txt` (build number and time),
  - replaces `~/jenkins_deploy/jenkins_project/current/` with this release,
  - runs a smoke test: imports the deployed `app.py` and checks that `greet("World")` returns the expected text. If the check fails, the stage fails.
- The deploy folder is outside the Jenkins workspace, so `cleanWs()` does not delete it. Set the `DEPLOY_DIR` environment variable to deploy somewhere else.

### Other changes to the given Jenkinsfile
- **Windows and Linux support.** The given file uses `sh` and `source venv/bin/activate`, which only work on Linux. A helper `run()` uses `sh` on Unix and `bat` on Windows. The stages call the venv's Python directly (`venv/bin/python` or `venv\Scripts\python.exe`) instead of `activate`, which works the same on both systems.
- **pytest, coverage and bandit** were added to `requirements.txt` (the lab file has only flake8).
- **`python -m pytest`** is used instead of `pytest`. It adds the project folder to `sys.path`, so `from app import greet` in `tests/` works.
- **Lint** checks `deploy.py` and `tests/` as well as `app.py`.
- **`post`** prints a success or failure message before `cleanWs()`.

### Pipeline output
Before the Jenkins run, I ran every stage's commands on Windows in a clean copy of the project, two times (a new venv, then an existing venv). All stages passed:

```
[Setup]          venv created, requirements installed
[Lint]           flake8: no errors
[Test]           tests/test_app.py::TestApp::test_greet PASSED   1 passed
[Coverage]       app.py   2 stmts   0 miss   100%
[Security Scan]  No issues identified.   Total lines of code: 61
[Deploy]         smoke test: greet('World') -> 'Hello, World from Zeina Sleiman!'
                 Deployment succeeded
```

<!-- TODO: add screenshots of the Jenkins Stage View and console output of the successful Python-CI-CD build -->
