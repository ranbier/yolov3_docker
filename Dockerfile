FROM ubuntu:22.04

RUN apt-get update && \
    apt-get install -y \
        build-essential \
        cmake \
        git \
        wget \
    && rm -rf /var/lib/apt/lists/*

RUN git clone https://github.com/pjreddie/darknet && \
    cd darknet && \
    make && \
    wget https://data.pjreddie.com/files/yolov3.weights

RUN cat << 'EOF' > /entrypoint.sh 
#!/bin/bash
set -e

cd /darknet

if [ "$#" -lt 1 ]; then
    INPUT="data/dog.jpg"
else
    INPUT="$1"
    shift
fi

if [[ "$INPUT" =~ ^https?:// ]]; then
    wget "$INPUT" -O input.jpg
    INPUT="input.jpg"
fi

exec ./darknet detector test cfg/coco.data cfg/yolov3.cfg yolov3.weights "$INPUT" "$@"

EOF

RUN chmod +x /entrypoint.sh

ENTRYPOINT [ "/entrypoint.sh" ]