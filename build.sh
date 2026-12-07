#!/bin/sh
#
# Build JavEcho using only a JDK (javac + jar). No Maven/Ant/Gradle needed.
#
# Output:
#   build/javecho.jar   runnable jar (java -jar build/javecho.jar)
#   build/lib/*.jar     third-party jars it needs (referenced from the
#                       jar manifest, so keep lib/ next to javecho.jar)
#
# Usage: ./build.sh          build
#        ./build.sh clean    remove build/
set -e

cd "$(dirname "$0")"

BUILD=build
CLASSES=$BUILD/classes
MAIN=org.wonderly.ham.echolink.Javecho

if [ "$1" = "clean" ]; then
	rm -rf "$BUILD"
	exit 0
fi

# The Packer and SwingUtil libraries are git submodules.
if [ ! -f Packer/src/java/main/org/wonderly/awt/Packer.java ] ||
   [ ! -d SwingUtil/java/main/src1.5 ]; then
	echo "Fetching Packer and SwingUtil submodules..."
	git submodule update --init
fi

rm -rf "$BUILD"
mkdir -p "$CLASSES" "$BUILD/lib"

# Source roots: JavEcho itself plus the two submodules.
# EcholinkServerImpl is a separate, unfinished server experiment and is
# not part of the client (it is also excluded in Eclipse's .classpath).
find src/java/main Packer/src/java/main SwingUtil/java/main/src1.5 \
	-name '*.java' ! -name EcholinkServerImpl.java > "$BUILD/sources.txt"

CP=""
for j in modules/ext/*.jar; do
	CP="$CP${CP:+:}$j"
done

echo "Compiling $(wc -l < "$BUILD/sources.txt" | tr -d ' ') source files..."
javac -nowarn -encoding UTF-8 -d "$CLASSES" -cp "$CP" @"$BUILD/sources.txt"

# Toolbar icons are loaded from the classpath as images/<name>.
cp -R src/java/main/images "$CLASSES/"

# Manifest: main class plus a relative Class-Path to the bundled jars.
MANIFEST_CP=""
for j in modules/ext/*.jar; do
	cp "$j" "$BUILD/lib/"
	MANIFEST_CP="$MANIFEST_CP lib/$(basename "$j")"
done
{
	echo "Main-Class: $MAIN"
	# Manifest lines are limited to 72 bytes; wrap with leading-space
	# continuation lines.
	echo "Class-Path:$MANIFEST_CP" | fold -w 70 | sed '2,$s/^/ /'
} > "$BUILD/manifest.txt"

jar cfm "$BUILD/javecho.jar" "$BUILD/manifest.txt" -C "$CLASSES" .
rm "$BUILD/sources.txt"

echo "Built $BUILD/javecho.jar"
echo "Run with: java -jar $BUILD/javecho.jar"
