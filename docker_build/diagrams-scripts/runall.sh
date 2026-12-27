#!/bin/sh

# Clean and regenerate all the images.

rm -rf /diagrams-data/images
mkdir -p /diagrams-data/images
/bin/sh /diagrams-scripts/generate.sh /diagrams-data/code
