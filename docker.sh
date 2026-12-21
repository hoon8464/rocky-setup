#!/bin/bash

set -e
set -o pipefail   # curl ... | tee 에서 다운로드 실패 시에도 멈추도록

echo "======================================="
echo " Docker + NVIDIA Container Toolkit 설치 (Rocky Linux)"
echo "======================================="

# Rocky Linux 버전 확인 (예: 9.5 → 9)
. /etc/os-release
if [ "$ID" != "rocky" ]; then
    echo "Rocky Linux 가 아닙니다. (ID=$ID)"
    exit 1
fi
VERSION="${VERSION_ID%%.*}"
case "$VERSION" in
    8|9|10) ;;
    *)
        echo "지원하지 않는 Rocky Linux 버전입니다. ($VERSION_ID)"
        exit 1
        ;;
esac
echo "Rocky Linux Version : $VERSION_ID"

# Rocky 에 기본으로 깔린 podman/buildah 등은 Docker 와 충돌하므로 제거
sudo dnf remove -y docker docker-client docker-client-latest docker-common \
    docker-latest docker-latest-logrotate docker-logrotate docker-engine \
    podman buildah runc || true

# Docker 공식 저장소 등록 (Rocky 는 RHEL 호환이므로 rhel 저장소 사용)
# curl 이 없을 때만 설치 (최소 설치판에는 curl-minimal 이 있어서 curl 을 설치하면 충돌)
command -v curl >/dev/null || sudo dnf install -y curl
curl -fsSL https://download.docker.com/linux/rhel/docker-ce.repo | \
sudo tee /etc/yum.repos.d/docker-ce.repo > /dev/null

# Docker 설치 (Docker Compose Plugin 포함)
sudo dnf install -y docker-ce docker-ce-cli containerd.io \
    docker-buildx-plugin docker-compose-plugin

# Docker 서비스 시작
sudo systemctl enable --now docker

# NVIDIA Container Toolkit Repository 등록
curl -fsSL https://nvidia.github.io/libnvidia-container/stable/rpm/nvidia-container-toolkit.repo | \
sudo tee /etc/yum.repos.d/nvidia-container-toolkit.repo > /dev/null

# 패키지 설치
sudo dnf install -y nvidia-container-toolkit

# Docker Runtime 설정
sudo nvidia-ctk runtime configure --runtime=docker

# Docker 재시작
sudo systemctl restart docker

# docker 그룹 추가 (root가 아닌 일반 사용자로 사용할 경우)
if [ "$SUDO_USER" ]; then
    sudo usermod -aG docker "$SUDO_USER"
elif [ "$(id -u)" -ne 0 ]; then
    sudo usermod -aG docker "$USER"
fi

echo
echo "======================================="
echo " 설치 확인"
echo "======================================="

docker --version
docker compose version
nvidia-ctk --version

echo
echo "GPU 테스트"
echo "docker run --rm --gpus all nvidia/cuda:13.0.0-base-ubuntu24.04 nvidia-smi"

echo
echo "설치 완료"
echo "로그아웃 후 다시 로그인하거나 재부팅하면 docker 그룹 권한이 적용됩니다."
