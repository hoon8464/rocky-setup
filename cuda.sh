#!/bin/bash

set -e
set -o pipefail   # curl ... | tee 에서 다운로드 실패 시에도 멈추도록

echo "======================================="
echo " NVIDIA CUDA 13 설치 (Rocky Linux)"
echo "======================================="

# Rocky Linux 버전 확인 (예: 9.5 → 9)
. /etc/os-release
if [ "$ID" != "rocky" ]; then
    echo "Rocky Linux 가 아닙니다. (ID=$ID)"
    exit 1
fi
VERSION="${VERSION_ID%%.*}"

case "$VERSION" in
    8)
        CUDA_REPO="rhel8"
        CUDA_PACKAGE="cuda-toolkit-13-0"
        CUDA_PATH="/usr/local/cuda-13.0"
        ;;
    9)
        CUDA_REPO="rhel9"
        CUDA_PACKAGE="cuda-toolkit-13-0"
        CUDA_PATH="/usr/local/cuda-13.0"
        ;;
    10)
        CUDA_REPO="rhel10"
        CUDA_PACKAGE="cuda-toolkit-13-0"
        CUDA_PATH="/usr/local/cuda-13.0"
        ;;
    *)
        echo "지원하지 않는 Rocky Linux 버전입니다. ($VERSION_ID)"
        exit 1
        ;;
esac

echo
echo "Rocky Version  : $VERSION_ID"
echo "CUDA Repo      : $CUDA_REPO"
echo "CUDA Package   : $CUDA_PACKAGE"
echo "CUDA Path      : $CUDA_PATH"

# =======================================
# CUDA Repository 등록
# =======================================

echo
echo "======================================="
echo " CUDA Repository 등록"
echo "======================================="

# curl 이 없을 때만 설치 (최소 설치판에는 curl-minimal 이 있어서 curl 을 설치하면 충돌)
command -v curl >/dev/null || sudo dnf install -y curl

curl -fsSL "https://developer.download.nvidia.com/compute/cuda/repos/${CUDA_REPO}/x86_64/cuda-${CUDA_REPO}.repo" | \
sudo tee /etc/yum.repos.d/cuda-${CUDA_REPO}.repo > /dev/null

sudo dnf clean expire-cache
sudo dnf -y makecache   # -y: 저장소 서명키(GPG) 자동 승인

# =======================================
# CUDA Toolkit 설치
# =======================================

echo
echo "======================================="
echo " CUDA Toolkit 설치"
echo "======================================="

# 설치 가능한 패키지인지 먼저 확인
if ! sudo dnf -q -y info "$CUDA_PACKAGE" >/dev/null 2>&1; then
    echo
    echo "ERROR: CUDA 패키지를 찾을 수 없습니다."
    echo "Package: $CUDA_PACKAGE"
    echo
    echo "현재 설치 가능한 CUDA Toolkit:"
    sudo dnf -q list --available 'cuda-toolkit-[0-9]*' || true
    exit 1
fi

sudo dnf install -y "$CUDA_PACKAGE"

# =======================================
# CUDA 경로 확인
# =======================================

echo
echo "======================================="
echo " CUDA 설치 경로 확인"
echo "======================================="

if [ ! -d "$CUDA_PATH" ]; then
    echo "지정된 CUDA 경로를 찾을 수 없습니다:"
    echo "$CUDA_PATH"
    echo
    echo "현재 /usr/local/cuda* 확인:"
    ls -ld /usr/local/cuda* 2>/dev/null || true
    exit 1
fi

# =======================================
# cuDNN 설치
# =======================================

echo
echo "======================================="
echo " cuDNN 설치"
echo "======================================="

if sudo dnf -q -y info cudnn >/dev/null 2>&1; then
    sudo dnf install -y cudnn
else
    echo "cudnn 패키지를 찾을 수 없습니다."
    echo "CUDA 설치는 완료되었지만 cuDNN 설치를 건너뜁니다."
fi

# =======================================
# 환경 변수 설정
# =======================================

echo
echo "======================================="
echo " 환경 변수 설정"
echo "======================================="

PATH_LINE="export PATH=${CUDA_PATH}/bin:\$PATH"
LD_LIBRARY_LINE="export LD_LIBRARY_PATH=${CUDA_PATH}/lib64:\$LD_LIBRARY_PATH"

grep -qxF "$PATH_LINE" ~/.bashrc || \
    echo "$PATH_LINE" >> ~/.bashrc

grep -qxF "$LD_LIBRARY_LINE" ~/.bashrc || \
    echo "$LD_LIBRARY_LINE" >> ~/.bashrc

# 현재 쉘에도 적용
export PATH="${CUDA_PATH}/bin:$PATH"
export LD_LIBRARY_PATH="${CUDA_PATH}/lib64:${LD_LIBRARY_PATH:-}"

# =======================================
# 설치 확인
# =======================================

echo
echo "======================================="
echo " 설치 확인"
echo "======================================="

echo
echo "Driver Version"
nvidia-smi || true

echo
echo "CUDA Compiler"
nvcc --version || true

echo
echo "CUDA 설치 경로"
ls -ld /usr/local/cuda* 2>/dev/null || true

# =======================================
# burn.sh 이동
# =======================================

# 이미 홈 디렉터리에서 실행 중이면 옮길 필요 없음
if [ -f "./burn.sh" ] && [ "$(pwd -P)" != "$(cd ~ && pwd -P)" ]; then
    mv ./burn.sh ~/
    echo
    echo "burn.sh를 홈 디렉터리로 이동했습니다."
fi

# =======================================
# 완료
# =======================================

echo
echo "======================================="
echo " CUDA 설치 완료"
echo "======================================="

echo
echo "Rocky Version  : $VERSION_ID"
echo "CUDA Package   : $CUDA_PACKAGE"
echo "CUDA Path      : $CUDA_PATH"

echo
echo "환경 변수 적용:"
echo "source ~/.bashrc"

echo
echo "재부팅을 권장합니다:"
echo "sudo reboot"

echo
echo "======================================="
