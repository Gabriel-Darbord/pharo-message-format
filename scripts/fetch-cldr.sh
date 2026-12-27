#!/bin/sh
# Fetch what the data of the library is made from, at pinned versions, and check it.
#
#   scripts/fetch-cldr.sh DIRECTORY [49.1.0 | 48.2.0]
#
# DIRECTORY then holds `cldr` and `ucd`, the Unicode character database. In `cldr` are
# cldr-json, and what it leaves out: `common/main` and `common/supplemental/units.xml` of
# CLDR itself. The scale of Beaufort is only in the tools of the same release of CLDR, in
# `UnitConverter.java`. CLDR has no table of the Umm al-Qura calendar at all: it comes from
# `islamcal.cpp` of ICU.
# docs/data.md says how to make `data/` from them.
set -eu

directory=${1:?"usage: fetch-cldr.sh DIRECTORY [VERSION]"}
version=${2:-49.1.0}
unicode=17.0.0
icu=release-78.3

case $version in
  49.1.0)
    core=49.1
    sum=a93c09360f999c13439ae0fe6a10bf6c6e41cd95180180d99fd02abcc339f014
    xml=948c19a20b6d5c2856b6f4ee9bed2754503f7d0e49af3293873f451aee17a90a
    scale=8a3b6e98a95b6e4b5160e0378a95cea74d628a8e21b061bc7111f8ffbd75cb11 ;;
  48.2.0)
    core=48.2
    sum=084d98b3f01454e7a2af9dbf5fb4adc7205f42a0808a9fd3ecf74ecfb116339a
    xml=d2844f9dbf6124d11a7b047f5381a467902d82a673be3d658f4c0791ffa0b83b
    scale=3da63545f7249036eafb9f13cd841450d27efa0ab6fff7ccb3bfa8410fdef5c4 ;;
  *) echo "The version $version has no checksum here" >&2; exit 1 ;;
esac

check() {
  echo "$1  $2" | shasum -a 256 -c - >/dev/null || { echo "$2 is not the expected file" >&2; exit 1; }
}

mkdir -p "$directory/cldr" "$directory/ucd"
cd "$directory"

curl -sSfL --retry 5 --retry-all-errors -o cldr.zip "https://github.com/unicode-org/cldr-json/releases/download/$version/cldr-$version-json-full.zip"
check "$sum" cldr.zip
unzip -q -o cldr.zip -d cldr
rm cldr.zip
curl -sSfL --retry 5 --retry-all-errors -o core.zip "https://unicode.org/Public/cldr/$core/core.zip"
check "$xml" core.zip
unzip -q -o core.zip 'common/main/*' common/supplemental/units.xml -d cldr
rm core.zip
curl -sSfL --retry 5 --retry-all-errors -o cldr/UnitConverter.java "https://raw.githubusercontent.com/unicode-org/cldr/release-$(echo "$core" | tr . -)/tools/cldr-code/src/main/java/org/unicode/cldr/util/UnitConverter.java"
check "$scale" cldr/UnitConverter.java
curl -sSfL --retry 5 --retry-all-errors -o cldr/islamcal.cpp "https://raw.githubusercontent.com/unicode-org/icu/$icu/icu4c/source/i18n/islamcal.cpp"
check a665b4eed397fc890786a27d27e80c754f71620101d79bc6a2b1bfa7d00bb6cb cldr/islamcal.cpp

for file in UnicodeData CompositionExclusions; do
  curl -sSf --retry 5 --retry-all-errors -o "ucd/$file.txt" "https://www.unicode.org/Public/$unicode/ucd/$file.txt"
done
check 2e1efc1dcb59c575eedf5ccae60f95229f706ee6d031835247d843c11d96470c ucd/UnicodeData.txt
check 2f239196ef3b5b61db5cc476e9bd80f534d15aa1b74e1be1dea5d042a344c85f ucd/CompositionExclusions.txt
echo "CLDR $version and Unicode $unicode are in $directory"
