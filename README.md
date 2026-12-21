# rocky-setup

Rocky Linux 용 Docker / CUDA / gpu-burn 설치 스크립트.
[ubuntu-setup](https://github.com/hoon8464/ubuntu-setup) 의 `docker.sh`, `cuda.sh`, `burn.sh` 를 Rocky Linux 에 맞게 바꾼 것입니다.
Rocky 버전(8 / 9 / 10)을 자동으로 확인해서 맞는 저장소를 사용합니다.

## 사용법

```bash
git clone https://github.com/hoon8464/rocky-setup
cd rocky-setup
./docker.sh   # Docker + Docker Compose + NVIDIA Container Toolkit
./cuda.sh     # CUDA Toolkit 13.0 + cuDNN (burn.sh 를 홈으로 이동)
cd ~ && ./burn.sh   # gpu-burn 빌드
```

NVIDIA 드라이버는 설치하지 않습니다 (Ubuntu 판과 동일). `nvidia-smi` 가 동작하는 상태에서 실행하세요.

## Ubuntu 판과 다른 점

| | Ubuntu | Rocky Linux |
|---|---|---|
| 패키지 관리자 | `apt` | `dnf` |
| 버전 확인 | `lsb_release -rs` (22.04) | `/etc/os-release` 의 `VERSION_ID` (9.5 → 9) |
| Docker | `docker.io` (Ubuntu 저장소) | `docker-ce` (Docker 공식 저장소) |
| CUDA 저장소 | `cuda-keyring.deb` 설치 | `cuda-rhelN.repo` 파일 등록 |
| 빌드 도구 | build-essential | `gcc-c++ make git` |

## 테스트 결과

Rocky Linux 8.10 / 9.9 / 10.3 컨테이너에서 일반 사용자(sudo)로 세 스크립트를 순서대로 실행해 확인했습니다.

- docker-ce 29.10, NVIDIA Container Toolkit 1.20, cuda-toolkit-13-0 (nvcc 13.0), cudnn 9 설치
- gpu-burn 빌드 성공, 두 번 실행해도 문제 없음
- 컨테이너에는 GPU 와 systemd 가 없어서 **실제 GPU 동작(nvidia-smi, gpu_burn 실행)과 Docker 서비스 시작은 확인하지 못했습니다.**
