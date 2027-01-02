#!/bin/bash

# Bootstrap a target box so plain ansible can run against it (python3).

sudo apt-get update
sudo apt-get install -y python3-minimal python3-apt
