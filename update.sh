#!/usr/bin/env bash

nix run nixpkgs#nh -- os switch . -H freya \
    --build-host root@bot.sakanai.dev \
    --target-host root@bot.sakanai.dev \
