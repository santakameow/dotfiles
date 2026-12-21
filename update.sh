#!/usr/bin/env bash

nix run nixpkgs#nh -- os switch . -H freya \
    --build-host root@freya.sakanai.dev \
    --target-host root@freya.sakanai.dev \
