#!/bin/bash
# gpu-burn (GPU 부하 테스트) 받아서 빌드 - Rocky Linux 용
# 사전 조건: cuda.sh 로 CUDA Toolkit 이 설치되어 있어야 합니다 (nvcc 필요)
set -e
set -o pipefail

# 빌드에 필요한 도구 (Ubuntu 의 build-essential 에 해당)
sudo dnf install -y git make gcc-c++

# CUDA 경로 (cuda.sh 가 ~/.bashrc 에 넣은 값이 아직 적용 안 된 경우 대비)
export PATH="/usr/local/cuda/bin:$PATH"

if [ ! -d gpu-burn ]; then
    git clone https://github.com/wilicc/gpu-burn.git
fi
cd gpu-burn
make
