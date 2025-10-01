# 使用阿里云提供的 Python 基础镜像（已确认）
FROM registry.cn-hangzhou.aliyuncs.com/awesome-digital-human/python:3.10.15-bookworm

# ---------- 1. 基础环境配置 ----------
# 中文编码 + 东八区时区
ENV LANG=C.UTF-8 LC_ALL=C.UTF-8
ENV TZ=Asia/Shanghai
RUN ln -snf /usr/share/zoneinfo/$TZ /etc/localtime && echo $TZ > /etc/timezone

# ---------- 2. 彻底替换 APT 源 ----------
# 备份原文件并改用阿里云 Debian 源
RUN sed -i 's@deb.debian.org@mirrors.aliyun.com@g' /etc/apt/sources.list.d/debian.sources && \
    sed -i 's@security.debian.org@mirrors.aliyun.com@g' /etc/apt/sources.list.d/debian.sources && \
    echo "deb http://mirrors.aliyun.com/debian/ bookworm main non-free non-free-firmware" > /etc/apt/sources.list && \
    echo "deb http://mirrors.aliyun.com/debian/ bookworm-updates main non-free non-free-firmware" >> /etc/apt/sources.list && \
    echo "deb http://mirrors.aliyun.com/debian-security/ bookworm-security main non-free non-free-firmware" >> /etc/apt/sources.list

# ---------- 3. 安装系统依赖 ----------
RUN apt-get clean && \
    apt-get update -y --fix-missing && \
    apt-get install -y --no-install-recommends \
        git \
        g++ \
        ffmpeg \
        libsm6 \
        libxext6 \
        libgl1 \
        python3-pip && \
    rm -rf /var/lib/apt/lists/*

# ---------- 4. 强制升级 pip 并设置国内源 ----------
RUN python3 -m pip install --upgrade pip && \
    pip config set global.index-url https://mirrors.aliyun.com/pypi/simple/ && \
    pip config set install.trusted-host mirrors.aliyun.com

# ---------- 5. 安装 Python 依赖 ----------
COPY requirements.txt /workspace/requirements.txt
WORKDIR /workspace
RUN pip install --no-cache-dir -r requirements.txt

# ---------- 6. 复制代码并启动 ----------
ADD . /workspace
ENTRYPOINT ["python3", "main.py"]