#!/bin/bash

# Cron launcher
# -------------------
# A Moodle cron process is continuously executed until the container is shut down. The
# cron process is started and immediately placed in the background so that the script
# can listen for shutdown signals. If such a signal is received, the cron process is
# killed and the script exits.
#
# The cron process is kept alive to process ad-hoc tasks, before exiting. The keep-alive
# duration is configurable via the MOODLE_CRON_KEEP_ALIVE environment variable; default
# 59 seconds.
#
# The process may fail immediately if Moodle has not been installed yet, there is upgrade
# in progress, or there is a configuration problem, so an exponential back-off mechanism
# will delay the start of the next execution by up to 5 minutes to prevent this script
# from looping furiously and consuming CPU capacity unnecessarily.
#
# This script should be executed from the directory where Moodle is installed, which
# should be the default working directory of the Docker container.

# Five minutes in seconds
MAX_DELAY=300
delay=1
child=0
stopping=false
keep_alive=${MOODLE_CRON_KEEP_ALIVE:-59}

handle_shutdown() {
    stopping=true
    echo "Shutdown signal received"

    if (( child > 0 )); then
        kill -TERM "$child" 2>/dev/null || true
        wait "$child" 2>/dev/null || true
    fi

    exit 0
}

trap handle_shutdown SIGTERM SIGINT SIGQUIT

while ! "$stopping"; do
    php admin/cli/cron.php --keep-alive=${keep_alive} &
    child=$!

    wait "$child"
    status=$?
    child=0

    if "$stopping"; then
        exit 0
    fi

    if (( status == 0 )); then
        # A normal run completed; retry immediately.
        delay=1
    else
        printf 'Moodle cron exited with status %d; retrying in %d seconds\n' \
            "$status" "$delay" >&2

        sleep "$delay"

        # Exponential backoff, capped at MAX_DELAY.
        (( delay < MAX_DELAY )) && delay=$((delay * 2))
        (( delay > MAX_DELAY )) && delay=$MAX_DELAY
    fi
done
