#!/bin/bash

printUsage() {
    local callingScript=$(basename "$0")

    echo ""
    echo "Usage:"
    echo "  ./${callingScript} <data source name> [json file]"
    echo ""
    echo "Examples:"
    echo "  ./${callingScript} Dev1"
    echo "  ./${callingScript} Dev1 prod-jdbc.json"
    echo ""

    exit 1
}

source ./env.sh

dataSource="$1"

DEFAULT_JSON_FILE="jdbc-schema.json"

if [ -n "$2" ]; then
    JSON_FILE="$2"
else
    JSON_FILE="$DEFAULT_JSON_FILE"
fi

if [ -z "$dataSource" ]; then
    printUsage
fi

if [ -z "$JAVA_HOME" ] || [ ! -d "$JAVA_HOME/lib" ]; then
    echo "The JRE was not found in current directory JAVA_HOME"
    echo "Please edit your environment and set the JAVA_HOME variable"
    echo "e.g.: export JAVA_HOME=<PATH>"
    exit 1
fi

"$JAVA_HOME/bin/java" -jar jdbc-tester.jar "$dataSource" "$JSON_FILE"