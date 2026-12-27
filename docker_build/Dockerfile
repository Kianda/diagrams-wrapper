FROM python:3.14-alpine

RUN apk add --no-cache graphviz ttf-freefont inotify-tools nano tzdata
RUN pip install --no-cache-dir diagrams

RUN echo "alias ll='ls -allh'" > /etc/profile.d/alias-ll.sh

# the container runs as the host user, who has no home folder in here
ENV HOME=/tmp
# no __pycache__ folders next to your code
ENV PYTHONDONTWRITEBYTECODE=1

ADD "diagrams-scripts" "/diagrams-scripts"

CMD ["/bin/sh", "/diagrams-scripts/files-monitor.sh"]
