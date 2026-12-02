#!/bin/bash
set -e

rm -f /warawacchi_marocchi/tmp/pids/server.pid

exec "$@"