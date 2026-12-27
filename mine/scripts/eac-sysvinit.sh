#!/bin/bash
# Create eac-sysvinit-<date>.<hash>.tar.xz from git.
# Usage: ./fetch-source.sh [-f] [-d date] [-o dir]
set -e

cd $(dirname $0) ; CWD=$(pwd)

PRGNAM=eac-sysvinit
REPO=https://github.com/nater1983/Gentoo-EAC-v2-Fortnite.git
BRANCH=${BRANCH:-slackware64-currnet}
OUTDIR=${CWD}/src
FORCE=NO
CUSTDATE=

while getopts "fd:o:h" Option; do
  case $Option in
    f ) FORCE=YES ;;
    d ) CUSTDATE=$OPTARG ;;
    o ) OUTDIR=$(cd "$OPTARG"; pwd) ;;
    * ) sed -n '2,3s/^# //p' $0; exit ;;
  esac
done

WORK=$(mktemp -d)
trap 'rm -rf "$WORK"' EXIT

git clone -b $BRANCH $REPO $WORK/repo
cd $WORK/repo
if [ -n "$CUSTDATE" ]; then
  REV=$(git rev-list -n1 --before="$CUSTDATE" HEAD)
  [ -n "$REV" ] || { echo "No commit before $CUSTDATE" >&2; exit 1; }
  git checkout -q $REV
fi

# Version comes from the commit actually packaged
VERSION=$(git log -n1 --date=format:%Y%m%d --pretty=format:%cd.%h)
NAME=$PRGNAM-$VERSION
TARBALL=$OUTDIR/$NAME.tar.xz

if [ $FORCE = NO ] && [ -f $TARBALL ]; then
  echo "$TARBALL exists, use -f to overwrite." >&2
  exit 1
fi

cp -av $WORK/repo $WORK/$NAME
cp LICENSE $WORK/$NAME/
tar -C $WORK -Jcf $TARBALL $NAME
echo "$TARBALL"
