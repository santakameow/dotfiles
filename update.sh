#!/usr/bin/env bash

nix run nixpkgs#nh -- os switch . -H freya \
    --build-host root@sakanai.dev \
    --target-host root@sakanai.dev \
