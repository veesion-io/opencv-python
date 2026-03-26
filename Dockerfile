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

COPY . /src

ENV ENABLE_HEADLESS=1
ENV CMAKE_ARGS="-DWITH_FFMPEG=ON -DOPENCV_FFMPEG_ENABLE_LIBAVDEVICE=ON"

RUN pip wheel . --no-deps --verbose --wheel-dir /tmp/wheels

FROM scratch AS artifact
COPY --from=build /tmp/wheels/ /
