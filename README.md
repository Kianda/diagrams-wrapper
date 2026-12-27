## Description

This is just a low-effort wrapper built for [Diagrams](https://github.com/mingrammer/diagrams)

## Getting Started

1. Clone this repo
2. Run `./diagrams.sh start`
3. Write your code inside *data/code* folder (check *data/code_examples* for examples)
4. Automagically find your generated images inside *data/images* (after every file save)

> NOTE: Once the container has been started just forget about it and focus on the code.

## The *diagrams.sh* commands

```sh
./diagrams.sh start    # start (or restart) and draw what is new or changed
./diagrams.sh stop     # stop
./diagrams.sh logs     # follow what is being drawn, Ctrl+C to leave
./diagrams.sh all      # clear the images folder and draw everything again
./diagrams.sh update   # download the latest image and restart
./diagrams.sh shell    # open a shell inside the container
```

Every save prints one line in the logs: `✓` with the images made, or `✗` with the file, the line and the error.

## Settings

Optional: copy *.env.example* to *.env*, change what you need and run `./diagrams.sh start`.

- `TIMEZONE` - *timezone of the times shown in the logs (default: Europe/Rome)*

## Notes
- Only *.py* files are processed
- Files are processed at every **file-save**
- There's no need to commit the images, just the *.py* code
- The output image filename is defined inside the *.py* file (*check examples*)
- Always use `show=False`: there is no image viewer inside the container
- A *.py* file can import other *.py* files from its own folder
- When a *.py* file is deleted, its images are deleted too
- Path of *.py* files inside **data/code** is preserved and replicated inside **data/images** folder
- Filenames and folders with spaces are **allowed** but please... really... DON'T BE THAT GUY!

## Provided docker image

The *diagrams.sh* is working with my provided image (*[kianda/diagrams-wrapper](https://hub.docker.com/r/kianda/diagrams-wrapper/tags)*) but, if you want, you can build your own!

## Build your own image

*The **Dockerfile** will always build the latest version available!*

```sh
# STANDARD VERSION

# check latest release number -> https://github.com/mingrammer/diagrams/releases
# example: v0.24.1

cd docker_build

docker build -f Dockerfile --no-cache -t yourusername/diagrams-wrapper:v0.24.1 .
docker build -f Dockerfile --no-cache -t yourusername/diagrams-wrapper:latest .

docker push yourusername/diagrams-wrapper:v0.24.1
docker push yourusername/diagrams-wrapper:latest
```

```sh
# ONESHOT VERSION

# ensure 'docker login' is done

cd docker_build

VER=$(curl -s "https://api.github.com/repos/mingrammer/diagrams/releases" | jq -r '.[0].name') && \
echo "Latest version is: $VER" && echo "I will proceed in 4 seconds!" && sleep 4 && \
docker build -f Dockerfile --no-cache -t yourusername/diagrams-wrapper:$VER . && \
docker build -f Dockerfile -t yourusername/diagrams-wrapper:latest . && \
docker push yourusername/diagrams-wrapper:$VER && \
docker push yourusername/diagrams-wrapper:latest

```

## Support

[!["Buy Me A Coffee"](https://buymeacoffee.com/assets/img/custom_images/yellow_img.png)](https://buymeacoffee.com/kianda)
