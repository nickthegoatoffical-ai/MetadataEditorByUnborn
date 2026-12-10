#!/usr/bin/env bash
# Compiles the engine for Java 8 source level (what Android desugars) and runs the JVM tests.
set -euo pipefail
cd "$(dirname "$0")/.."
OUT=$(mktemp -d)
javac --release 8 -Xlint:all -d "$OUT" app/src/main/java/com/fate/metadatastringeditor/engine/*.java core-test/CoreTest.java
java -cp "$OUT" CoreTest
