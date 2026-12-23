# giise2ebench-st-fullteaching

## IRON RULE

**Before doing any work in this repository, run the setup script:**

- Linux/macOS: `./deploy.sh fetch`
- Windows: `.\deploy.ps1 fetch`

This clones [retorch-st-fullteaching](https://github.com/giis-uniovi/retorch-st-fullteaching)
and populates two gitignored folders at the repo root: `sut/` and `testselenium-java/`.
**Neither folder exists after a fresh `git clone` of this repo** — they are fetched
on demand and are never committed. Any task that touches the application code, the
test suite, or the RETORCH configuration is impossible until the script has been run.
If those folders are missing, run the script first — do not try to work around their
absence, and do not assume a previous session already fetched them.

## What this repo is

A benchmark wrapper around the RETORCH FullTeaching System Test suite. This repo
itself only holds the deployment script, `docs/` (functional requirements),
`.gitignore`, and this file; the actual application and tests live upstream at
[giis-uniovi/retorch-st-fullteaching](https://github.com/giis-uniovi/retorch-st-fullteaching)
and are pulled in locally by `deploy.sh fetch` / `deploy.ps1 fetch`.

Upstream, that repo is a detached fork of
[FullTeaching](https://github.com/elastest/full-teaching) (an OpenVidu-based
educational video-conferencing platform, originally an ElasTest EU Project
demonstrator), instrumented with the
[RETORCH](https://github.com/giis-uniovi/retorch) scheduling framework and a
Selenium/Java end-to-end test suite.

## Layout after running the setup script

```
.
├── sut/                    # System Under Test: the FullTeaching web app
│   ├── Dockerfile
│   ├── docker-compose.yml
│   ├── pom.xml
│   └── src/                # FullTeaching application source
├── testselenium-java/          # Everything else from upstream: the E2E test suite
│   ├── .retorch/            # RETORCH scheduling configuration (TJOBs, envs, scripts)
│   ├── src/test/java/...    # Selenium test classes (JUnit + Selenium WebDriver)
│   ├── pom.xml               # Maven project for the test suite (Java 11)
│   ├── docker-compose.yml    # Stack used to run the SUT for local testing
│   ├── deploy-sut.sh         # Linux/Mac helper: build+start the SUT stack (as shipped upstream)
│   ├── deploy-sut.ps1        # Windows helper: build+start the SUT stack (as shipped upstream)
│   └── Jenkinsfile           # CI pipeline definition
├── deploy.sh                 # deployment script (up, down, fetch...)
├── deploy.ps1                 # same, for Windows
├── docs/
│   ├── userrequirements_en.md  # FullTeaching functional requirements (English)
│   └── userrequirements_es.md  # FullTeaching functional requirements (Spanish)
├── .gitignore
├── CLAUDE.md
└── README.md
```

`sut/` and `testselenium-java/` are gitignored and fetched on demand (see the iron
rule above); everything else in this tree is tracked in this repo.

## Working with the test suite

- The test suite is a standard Maven project (`testselenium-java/pom.xml`, Java 11).
  Run tests from inside `testselenium-java/`, e.g.:
  `mvn test -Dtest=FullTeachingEndToEndEChatTests -DTJOB_NAME=local -DSUT_URL=https://localhost:5000`
- All GIISE2EBench demonstrators share one deployment script, `deploy.sh` / `deploy.ps1`, at the repository root:
  `[up|down|logs|build|images|fetch] [--no-build]` (PowerShell: `-NoBuild`). `up` (default) deploys the same stack CI uses
  and waits until it answers. Only the "SUT configuration" block of the script differs between demonstrators; keep the rest
  identical. Deployment details are documented in the umbrella repository
  (<https://github.com/augustocristian/giise2ebench#deployment-of-the-suts>).
- `testselenium-java/.retorch/` holds the RETORCH framework configuration
  (test job definitions, environment files, container lifecycle scripts) used to
  schedule and run the suite under RETORCH.

## Functional requirements

`docs/userrequirements_en.md` and `docs/userrequirements_es.md` list the 16
numbered functional requirements for the FullTeaching application (courses,
classes, forum, live video sessions with intervention turns, registration,
profiles, calendar, etc.), in English and Spanish respectively. Use these as
the reference spec when relating test cases in `testselenium-java/` to the
feature they cover.

## Keeping sut/ and testselenium-java/ fresh

Both folders are regenerated from upstream and are gitignored — never hand-edit
them expecting the changes to persist, and never `git add` them. Re-run
`deploy.sh fetch` / `deploy.ps1 fetch` to pull the latest upstream state; it deletes
and replaces both folders each time.
