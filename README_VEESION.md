# Veesion wheel build and release

This repository includes a Docker-based build flow and a `Taskfile.yaml` to:

- build an OpenCV Python wheel locally
- publish that wheel to Veesion's devpi index with `uv`

The `Dockerfile` relies on a Python 3.14 base image that can be built from the Simone repository.

## Prerequisites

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
