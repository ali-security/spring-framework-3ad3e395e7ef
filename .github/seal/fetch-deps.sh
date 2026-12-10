#!/usr/bin/env bash
# Download the jars listed in deps.txt (plus the ECJ compiler) into $1.
set -euo pipefail
dest="$1"
here="$(cd "$(dirname "$0")" && pwd)"
mkdir -p "$dest/lib" "$dest/ecj"
fetch() { # path artifact version outdir
  local url="https://repo1.maven.org/maven2/$1/$2-$3.jar"
  [ -s "$4/$2-$3.jar" ] || curl -sSfL --retry 5 -o "$4/$2-$3.jar" "$url"
}
grep -vE '^\s*(#|$)' "$here/deps.txt" | while read -r p; do
  a="$(basename "$(dirname "$p")")"; v="$(basename "$p")"
  fetch "$p" "$a" "$v" "$dest/lib"
done
# Eclipse batch compiler: spring-build sets build.compiler=org.eclipse.jdt.core.JDTCompilerAdapter
# (common.properties, ecj 3.3.x); ECJ's class-file layout (no javac switch-map $N classes)
# is what the published jar contains.
fetch org/eclipse/jdt/core/compiler/ecj/3.3.1 ecj 3.3.1 "$dest/ecj"
ls -l "$dest/lib" "$dest/ecj"
