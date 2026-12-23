[![CI](https://github.com/augustocristian/giise2ebench-st-fullteaching/actions/workflows/ci.yml/badge.svg?branch=main)](https://github.com/augustocristian/giise2ebench-st-fullteaching/actions/workflows/ci.yml?query=branch%3Amain)
[![Quality Gate Status](https://sonarcloud.io/api/project_badges/measure?project=my%3Aretorch-st-fullteaching&metric=alert_status)](https://sonarcloud.io/summary/new_code?id=my%3Aretorch-st-fullteaching)

# GIISE2EBench: FullTeaching E2E test suite

<p align="center"><img src="img/hero-fullteaching.svg" alt="FullTeaching dashboard (courses and calendar) on desktop and mobile" width="900"/></p>

FullTeaching is a web teaching platform: courses, forum, files, attenders and live video sessions with chat and
intervention turns. FullTeaching is built with a Spring Boot, Angular, MySQL and OpenVidu stack. The system under test,
together with the Selenium suite, is retrieved on demand from the original repository
[retorch-st-fullteaching](https://github.com/giis-uniovi/retorch-st-fullteaching) (a pinned commit).

The benchmark is composed of four test suites, the Java + Selenium one and three migrations to different combinations of
programming languages and E2E test frameworks. The E2E test suite covers functionalities such as the user login and
profile, the course management, the forum, the links navigation, the REST operations and the chat and video sessions.
Cypress cannot drive several logged-in users at once, so its chat and video specs are written but skipped.

The four test suites cover the **16 functional requirements**; the relationship between the test cases and the
requirements that they cover is described in the [coverage matrix](docs/coverage-matrix.md).

## Cite us

### E2E benchmark

If you use this benchmark, please cite it as below (the same metadata is in [`CITATION.cff`](CITATION.cff)):

> Augusto, C., et al. (TODO: year). *TODO: article title*. TODO: journal, TODO: volume(TODO: issue), TODO: pages. https://doi.org/TODO

```bibtex
@article{TODO_AugustoE2EBenchmark,
  author  = {Augusto, Cristian and TODO},
  title   = {TODO},
  journal = {TODO},
  year    = {TODO},
  volume  = {TODO},
  number  = {TODO},
  pages   = {TODO},
  doi     = {TODO}
}
```

> TODO: placeholder until the article is published; replace every `TODO` field (authors, title, venue, year, DOI).

### System under test (FullTeaching)

The SUT does not ship a `CITATION.cff` (the `sut/` folder is fetched on demand from [retorch-st-fullteaching](https://github.com/giis-uniovi/retorch-st-fullteaching)), so please cite the upstream FullTeaching repository:

> Fuente, P. et al. *FullTeaching* [Computer software]. https://github.com/OpenVidu/full-teaching

```bibtex
@software{FullTeaching,
  author  = {Fuente, Pablo and others},
  title   = {{FullTeaching}},
  url     = {https://github.com/OpenVidu/full-teaching},
  license = {Apache-2.0}
}
```

> TODO: this entry is built from the metadata found in the SUT (author in the frontend `package.json`, repository URL and Apache-2.0 license) and has not been confirmed with the upstream authors. Complete it (full author list, year, version) if a formal reference is preferred.

---

<p align="center">
  <a href="https://giis.uniovi.es/"><img src="img/giis-footer.svg" alt="GIIS - Software Engineering Research Group, University of Oviedo" height="28"/></a>
</p>
