FROM ubuntu:24.04 AS builder_env

# Env variables
ENV DEBIAN_FRONTEND=noninteractive \
    PYTHONPATH="/code/SuperBuild/install/lib/python3.12/dist-packages:/code/SuperBuild/install/bin/opensfm" \
    LD_LIBRARY_PATH="/code/SuperBuild/install/lib"

# Prepare directories
WORKDIR /code

# Copy necessary files
COPY scripts/linux/base.sh scripts/linux/base.sh
COPY scripts/linux/prepare_develop.sh scripts/linux/prepare_develop.sh
COPY requirements.txt requirements.txt
COPY snap/ snap/

# Install develop dependencies
RUN bash scripts/linux/prepare_develop.sh

# END builder_env

FROM builder_env AS builder

COPY docker docker
COPY SuperBuild SuperBuild
COPY scripts/linux/build.sh scripts/linux/build.sh

# Install and compile then clean
RUN bash scripts/linux/build.sh 


# ### END Builder

### Use a second image for the final asset to reduce the number and
# size of the layers.
FROM ubuntu:24.04

# Env variables
ENV DEBIAN_FRONTEND=noninteractive \
    PYTHONPATH="/code/SuperBuild/install/lib/python3.12/dist-packages:/code/SuperBuild/install/bin/opensfm" \
    LD_LIBRARY_PATH="/code/SuperBuild/install/lib" \
    PDAL_DRIVER_PATH="/code/SuperBuild/install/bin"

WORKDIR /code

COPY scripts/linux/base.sh scripts/linux/base.sh
COPY scripts/linux/prepare_runtime.sh scripts/linux/prepare_runtime.sh
COPY snap/ snap/

# Install shared libraries that we depend on via APT, but *not*
# the -dev packages to save space!
RUN bash scripts/linux/prepare_runtime.sh \
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/* /tmp/* /var/tmp/*

# Copy everything we built from the builder
COPY --from=builder /code /code

COPY . ./

ENV PATH="/code/venv/bin:$PATH"

# Run a smoke test on ODM and OpenSfM
RUN bash run.sh --help \
  && bash -c "eval $(python3 /code/opendm/context.py) && python3 -c 'from opensfm import io, pymap'"

# Entry point
ENTRYPOINT ["python3", "/code/run.py"]
