#!/bin/bash
keyring=/usr/share/debmirror/ubuntu-trustedkeys.kbx
arch=amd64
#section=main,restricted,universe,multiverse
section=main,restricted,universe,multiverse

# Ubuntu versions (LTS marked)
# 18.04 LTS  bionic
# 20.04 LTS  focal
# 22.04 LTS  jammy
# 24.04 LTS  noble
# 26.04 LTS  resolute
# Interim:
# 24.10  oracular
# 25.04  plucky
# 25.10  questing
release=noble,noble-updates,noble-security,noble-backports,jammy,jammy-updates,jammy-security,jammy-backports

#server=archive.ubuntu.com
#inPath=/ubuntu
server=archive.ubuntu.com
inPath=/ubuntu
proto=http
outPath=/opt/htdocs/mirror/ubuntu/

debmirror       -a $arch \
                --no-source \
                -s $section \
                -h $server \
                -d $release \
                -r $inPath \
                --keyring=$keyring \
                --progress \
                --method=$proto \
                $outPath
