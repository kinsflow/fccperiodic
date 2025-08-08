#!/usr/bin/env bash
PSQL="psql --username=freecodecamp --dbname=periodic_table -t --no-align -c"

if [[ -z $1 ]]; then
  echo "Please provide an element as an argument."
  exit 0
fi
 
INPUT="$1"

# Decide which field to query
if [[ $INPUT =~ ^[0-9]+$ ]]; then
  CONDITION="e.atomic_number = $INPUT"
elif [[ $INPUT =~ ^[A-Za-z]{1,2}$ ]]; then
  CONDITION="LOWER(e.symbol) = LOWER('$INPUT')"
else
  CONDITION="LOWER(e.name) = LOWER('$INPUT')"
fi

QUERY="
SELECT e.atomic_number,
       e.name,
       e.symbol,
       t.type,
       p.atomic_mass,
       p.melting_point_celsius,
       p.boiling_point_celsius
FROM elements e
JOIN properties p USING (atomic_number)
JOIN types t ON p.type_id = t.type_id
WHERE $CONDITION;
"

ROW="$($PSQL "$QUERY")"

if [[ -z $ROW ]]; then
  echo "I could not find that element in the database."
  exit 0
fi

IFS="|" read -r ATOMIC_NUMBER NAME SYMBOL TYPE MASS MELT BOIL <<< "$ROW"

echo "The element with atomic number $ATOMIC_NUMBER is $NAME ($SYMBOL). It's a $TYPE, with a mass of ${MASS} amu. $NAME has a melting point of ${MELT} celsius and a boiling point of ${BOIL} celsius."

