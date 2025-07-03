#!/bin/bash

docker run --rm -it \
  --name n8n \
  -p 5678:5678 \
  -v n8n_data:/home/node/.n8n \
  -v "/Library/Application Support/Netskope/STAgent/data/nscacert.pem":/usr/local/share/ca-certificates/nscacert.pem \
  -v ./workflow_data:/data/files\
  -e NODE_EXTRA_CA_CERTS=/usr/local/share/ca-certificates/nscacert.pem \
  -e GENERIC_TIMEZONE="Europe/Paris" \
  -e TZ="Europe/Paris"  \
  docker.n8n.io/n8nio/n8n 
