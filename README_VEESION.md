# Veesion wheel build and release

This repository includes a Docker-based build flow and a `Taskfile.yaml` to:

- build an OpenCV Python wheel locally
- publish that wheel to Veesion's devpi index with `uv`

The `Dockerfile` relies on a Python 3.14 base image that can be built from the Simone repository.

## Prerequisites

- A **full Git checkout** of this repo as the Docker build context so `.git/` is copied into the image (`setup.py` runs `git submodule sync` and version logic uses Git). Do not add `.git/` to `.dockerignore`.
- Docker with BuildKit support
- [Task](https://taskfile.dev/) (`task` command)
- [uv](https://docs.astral.sh/uv/) (`uv` command)
- A valid devpi password exported as an environment variable:

```bash
export DEVPI_PASSWORD="your-password"
```

## Build a wheel

Run:

```bash
task build
```

What it does:

1. Builds the Docker image from `Dockerfile`
2. Builds the OpenCV headless wheel inside Docker
3. Exports the wheel to `dist/`
4. Prints the generated file (pattern: `dist/opencv_python*.whl`)

Example output filename:

`dist/opencv_python_headless-4.13.0.92-cp314-cp314t-linux_aarch64.whl`

### Wheel version (`4.13.0.92` vs `4.13.0+hash`)

Upstream `find_version.py` only appends `.92` when `git describe --tags` is a **single** token (detached exactly on tag `92`). One commit later you get `92-1-gabc123`, which becomes `4.13.0+abc123`.

`task build` avoids that by reading the **first** field of `git describe --tags` on the **host** (same “base” tag as `92` above) and passing it into the image as `OPENCV_PYTHON_WHEEL_RELEASE_TAG`, so the wheel becomes `4.13.0.92`. Override manually if needed:

`task build RELEASE_TAG=92`

## Publish the wheel to devpi

Run:

```bash
task publish
```

What it does:

1. Runs `build` first (task dependency)
2. Publishes `dist/opencv_python*.whl` using:

```bash
uv publish --index veesion-devpi --username veesion --password "${DEVPI_PASSWORD}" dist/opencv_python*.whl
```

## uv index configuration

`pyproject.toml` contains the required index configuration:

```toml
[[tool.uv.index]]
name = "veesion-devpi"
url = "https://devpi.tooling.veesion.io/veesion/veesion/discover/"
publish-url = "https://devpi.tooling.veesion.io/veesion/veesion/"
```
