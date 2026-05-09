#! /bin/sh

djade $@

if [ "$?" -eq 1 ]; then
    exit 0
fi
