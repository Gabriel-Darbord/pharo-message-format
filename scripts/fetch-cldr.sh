#!/bin/sh
# Fetch what the data of the library is made from, at pinned versions, and check it.
#
#   scripts/fetch-cldr.sh DIRECTORY [49.1.0 | 48.2.0]
#
# DIRECTORY then holds `cldr` and `ucd`, the Unicode character database. In `cldr` are
# cldr-json, and what it leaves out: `root.xml` and `units.xml` of CLDR itself. Two tables
# are only in the source of ICU: the one of the Umm al-Qura calendar in `islamcal.cpp`, and
# the one of the Beaufort scale in `units_converter.cpp`.
# docs/data.md says how to make `data/` from them.
set -eu

directory=${1:?"usage: fetch-cldr.sh DIRECTORY [VERSION]"}
version=${2:-49.1.0}
unicode=17.0.0
icu=release-78.3

case $version in
  49.1.0)
    tag=release-49-1
    sum=a93c09360f999c13439ae0fe6a10bf6c6e41cd95180180d99fd02abcc339f014
    root=7447cc014ec93a1425a2ab51e3d2b5cc48e6865c95350caa0fca36cbebcc93e6
    units=fa3b509179e5694360ccc777270ac0cae8a042fc32852f0fd2f53e594fc97444 ;;
  48.2.0)
    tag=release-48-2
    sum=084d98b3f01454e7a2af9dbf5fb4adc7205f42a0808a9fd3ecf74ecfb116339a
    root=f69ab139130793ab721b6d1be8c1385b9a051e0b7c5893615533bcfa7bab0448
    units=6ef31425565e76c456295ca9d2b140fed9da27bc67712228f0079dedbdf94614 ;;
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
curl -sSfL -o cldr/root.xml "https://raw.githubusercontent.com/unicode-org/cldr/$tag/common/main/root.xml"
check "$root" cldr/root.xml
curl -sSfL -o cldr/units.xml "https://raw.githubusercontent.com/unicode-org/cldr/$tag/common/supplemental/units.xml"
check "$units" cldr/units.xml
for file in islamcal units_converter; do
  curl -sSfL -o "cldr/$file.cpp" "https://raw.githubusercontent.com/unicode-org/icu/$icu/icu4c/source/i18n/$file.cpp"
done
check a665b4eed397fc890786a27d27e80c754f71620101d79bc6a2b1bfa7d00bb6cb cldr/islamcal.cpp
check 3ebe1ea3476508900a489db474590cbc3587b7bfd238092d29d5fb76159ece02 cldr/units_converter.cpp

for file in UnicodeData CompositionExclusions; do
  curl -sSf -o "ucd/$file.txt" "https://www.unicode.org/Public/$unicode/ucd/$file.txt"
done
check 2e1efc1dcb59c575eedf5ccae60f95229f706ee6d031835247d843c11d96470c ucd/UnicodeData.txt
check 2f239196ef3b5b61db5cc476e9bd80f534d15aa1b74e1be1dea5d042a344c85f ucd/CompositionExclusions.txt
echo "CLDR $version and Unicode $unicode are in $directory"
