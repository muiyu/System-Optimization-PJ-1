FROM ubuntu:22.04
RUN apt-get update && apt-get install -y --no-install-recommends python3 binutils libstdc++6 && rm -rf /var/lib/apt/lists/*
WORKDIR /app
COPY bin/llvm-bolt bin/
COPY workloads/ workloads/
COPY bench/ bench/
COPY scripts/run.py scripts/
COPY bin/LLVM-LICENSE.txt ./
ENV PATH=/app/bin:$PATH
ENTRYPOINT ["/usr/bin/python3", "/app/scripts/run.py"]
