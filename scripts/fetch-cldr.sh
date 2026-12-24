#!/bin/sh
# Fetch what the data of the library is made from, at pinned versions, and check it.
#
#   scripts/fetch-cldr.sh DIRECTORY [49.1.0 | 48.2.0]
#
# DIRECTORY then holds `cldr` (cldr-json) and `ucd` (the Unicode character database).
# docs/data.md says how to make `data/` from them.
set -eu

directory=${1:?"usage: fetch-cldr.sh DIRECTORY [VERSION]"}
version=${2:-49.1.0}
unicode=17.0.0

case $version in
  49.1.0) sum=a93c09360f999c13439ae0fe6a10bf6c6e41cd95180180d99fd02abcc339f014 ;;
  48.2.0) sum=084d98b3f01454e7a2af9dbf5fb4adc7205f42a0808a9fd3ecf74ecfb116339a ;;
  *) echo "The version $version has no checksum here" >&2; exit 1 ;;
esac

check() {
  echo "$1  $2" | shasum -a 256 -c - >/dev/null || { echo "$2 is not the expected file" >&2; exit 1; }
}

mkdir -p "$directory/cldr" "$directory/ucd"
cd "$directory"

curl -sSfL -o cldr.zip "https://github.com/unicode-org/cldr-json/releases/download/$version/cldr-$version-json-full.zip"
check "$sum" cldr.zip
unzip -q -o cldr.zip -d cldr
rm cldr.zip

for file in UnicodeData CompositionExclusions; do
  curl -sSf -o "ucd/$file.txt" "https://www.unicode.org/Public/$unicode/ucd/$file.txt"
done
check 2e1efc1dcb59c575eedf5ccae60f95229f706ee6d031835247d843c11d96470c ucd/UnicodeData.txt
check 2f239196ef3b5b61db5cc476e9bd80f534d15aa1b74e1be1dea5d042a344c85f ucd/CompositionExclusions.txt
echo "CLDR $version and Unicode $unicode are in $directory"
