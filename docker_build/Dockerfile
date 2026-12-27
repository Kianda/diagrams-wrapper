FROM python:3.14-alpine

RUN apk add --update --no-cache
RUN apk add curl graphviz gcc libc-dev libffi-dev ttf-freefont coreutils findutils inotify-tools nano tzdata

RUN echo "alias ll='ls -allh'" >> /etc/profile.d/alias-ll.sh

RUN python3 -m ensurepip
RUN pip3 install --no-cache --upgrade pip setuptools
RUN pip3 install diagrams

# the container runs as the host user, who has no home folder in here
ENV HOME=/tmp
# no __pycache__ folders next to your code
ENV PYTHONDONTWRITEBYTECODE=1

ADD "diagrams-scripts" "/diagrams-scripts"

CMD ["/bin/sh", "/diagrams-scripts/files-monitor.sh"]
#ENTRYPOINT ["sleep", "infinity"]
