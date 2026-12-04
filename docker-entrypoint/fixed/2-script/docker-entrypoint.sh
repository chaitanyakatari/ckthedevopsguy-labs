#!/bin/sh
echo "entrypoint: preparing config"
exec orders-api "$@"
