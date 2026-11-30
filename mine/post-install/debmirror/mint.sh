#!/bin/bash
keyring=/usr/share/debmirror/mint-trustedkeys.kbx
arch=amd64,i386
#section=main,upstream,import,backport
section=main,upstream,import,backport,romeo,universe,multiverse
# Mint versions:
# 20    ulyana
# 20.1  ulyssa
# 20.2  uma
# 20.3  una
# 21    vanessa
# 21.1  vera
# 21.2  victoria
# 21.3  virginia
# 22    wilma
# 22.1  xia
# 22.2  zara
release=xia,zara,zena

#server=mirror.csclub.uwaterloo.ca
#inPath=/linuxmint-packages
server=packages.linuxmint.com
inPath=/
proto=http
outPath=/opt/htdocs/mirror/mint/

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
lftp -c "mirror --parallel=4 --verbose --continue --only-newer http://$server/db $outPath/db"
