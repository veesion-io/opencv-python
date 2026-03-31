FROM python:3.14t AS build

WORKDIR /src

RUN apt-get update && apt-get install -y \
    git \
    build-essential \
    libavcodec-dev \
    libavformat-dev \
    libswscale-dev \
    ffmpeg \
    pkg-config \
    libavutil-dev \
    libswresample-dev \
    libavdevice-dev \
    && rm -rf /var/lib/apt/lists/*

RUN pip install --no-cache-dir numpy

# Entire repository including `.git/` must be in the build context (use a full
# clone from the repo root, not a source tarball without `.git`). See `.dockerignore`.
COPY . /src

# `setup.py` invokes git (submodule sync, etc.); avoid "dubious ownership" in Docker.
RUN git config --global --add safe.directory /src

ENV ENABLE_HEADLESS=1
ENV CMAKE_ARGS="-DWITH_FFMPEG=ON -DOPENCV_FFMPEG_ENABLE_LIBAVDEVICE=ON"
# Set by `task build` from host `git describe` (e.g. 92) → wheel 4.13.0.92 instead of 4.13.0+hash.
ARG OPENCV_PYTHON_WHEEL_RELEASE_TAG=
ENV OPENCV_PYTHON_WHEEL_RELEASE_TAG=${OPENCV_PYTHON_WHEEL_RELEASE_TAG}

RUN pip wheel . --no-deps --verbose --wheel-dir /tmp/wheels

FROM scratch AS artifact
COPY --from=build /tmp/wheels/ /
