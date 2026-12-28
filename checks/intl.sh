#!/bin/sh
# Make all that the comparison with Intl and ICU4J reads, at pinned versions.
#
#   checks/intl.sh DIRECTORY [COUNT] [SEED]
#
# DIRECTORY then holds:
# - `cldr`, the release of CLDR that the ICU of Node has;
# - `zoneinfo`, the time zones that Node has;
# - `cases`, one file of random cases for each subject, each with about COUNT of them, and
#   the days from 1900 to 2100 in each calendar;
# - `cases/reading.jsonl`, random texts with the numbers that ICU4J reads in them.
# It needs Node 26.0.0, and Java 17 or later for ICU4J.
# The class MFIntlConformanceTest compares them, when the variable MESSAGEFORMAT_INTL of the
# environment names DIRECTORY.
set -eu

directory=${1:?"usage: intl.sh DIRECTORY [COUNT] [SEED]"}
count=${2:-21000}
seed=${3:-1}
checks=$(cd "$(dirname "$0")" && pwd)

# The answers of another version of ICU, or of the time zones, are other answers.
expected='78.3 2026a'
found=$(node --print '`${process.versions.icu} ${process.versions.tz}`')
if [ "$found" != "$expected" ]; then
  echo "Node 26.0.0 has ICU and time zones $expected, and this one has $found" >&2
  exit 1
fi

mkdir -p "$directory/cases"
[ -d "$directory/cldr" ] || "$checks/../scripts/fetch-cldr.sh" "$directory" 48.2.0
cd "$directory"

if [ ! -d zoneinfo ]; then
  wheel=tzdata-2026.1-py2.py3-none-any.whl
  curl -sSfL --retry 5 --retry-all-errors -o "$wheel" "https://files.pythonhosted.org/packages/b0/70/d460bd685a170790ec89317e9bd33047988e4bce507b831f5db771e142de/$wheel"
  echo "4b1d2be7ac37ceafd7327b961aa3a54e467efbdb563a23655fbfe0d39cfc42a9  $wheel" | shasum -a 256 -c - >/dev/null
  unzip -q "$wheel" 'tzdata/zoneinfo/*'
  mv tzdata/zoneinfo zoneinfo
  rmdir tzdata
  rm "$wheel"
fi

# Intl leaves out the languages that it does not have.
for file in "$checks"/../data/*.jsonl; do basename "$file" .jsonl; done | grep -v '^supplemental$' > locales.txt

cases() {
  node "$checks/intl-cases.mjs" locales.txt "$count" "$seed" "$2" > "cases/$1.jsonl"
}
cases messages cardinal,ordinal,number,number,number,percent,currency,currency,unit,date,date,date
cases relative-times relativeTime
cases lists list
cases number-ranges cardinalRange,numberRange,percentRange,currencyRange,unitRange
cases date-ranges dateRange
cases calendars calendar
cases calendar-ranges calendarRange
cases digits digits
node "$checks/calendar-days.mjs" > cases/days.jsonl

# ICU4J has the same version of ICU and CLDR as Node.
jar=icu4j-78.3.jar
if [ ! -f "$jar" ]; then
  curl -sSfL --retry 5 --retry-all-errors -o "$jar.part" "https://repo1.maven.org/maven2/com/ibm/icu/icu4j/78.3/$jar"
  echo "e962c1758d9659ea1e1fbab99c58683f654d304e1126ace19aaabfe39e0edb25  $jar.part" | shasum -a 256 -c - >/dev/null
  mv "$jar.part" "$jar"
fi
java -cp "$jar" "$checks/ReadingCases.java" locales.txt "$count" "$seed" > cases/reading.jsonl
