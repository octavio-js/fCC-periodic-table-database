#!/bin/bash

PSQL="psql --username=freecodecamp --dbname=periodic_table -t --no-align -c"

if [[ -z "$1" ]]; then
  echo "Please provide an element as an argument."
  exit 0
fi

ATOMIC_NUMBER=$($PSQL "SELECT atomic_number FROM elements WHERE symbol='$1' OR name='$1'")

if [[ -z $ATOMIC_NUMBER ]]; then
  RESULT_BY_ATOMIC_NUMBER=$($PSQL "SELECT atomic_number FROM elements WHERE atomic_number=$1")

  if [[ -z $RESULT_BY_ATOMIC_NUMBER ]]; then
    echo "I could not find that element in the database."
    exit 0
  fi
  ATOMIC_NUMBER=$RESULT_BY_ATOMIC_NUMBER
fi


JOIN_RESULT=$($PSQL "SELECT elements.atomic_number, symbol, name, atomic_mass, melting_point_celsius, boiling_point_celsius, type FROM elements JOIN properties on elements.atomic_number = properties.atomic_number JOIN types ON properties.type_id = types.type_id WHERE elements.atomic_number = $ATOMIC_NUMBER;")

echo "$JOIN_RESULT" | while IFS='|' read ATOMIC_NUMBER SYMBOL NAME ATOMIC_MASS MPC BPC TYPE
  do
    echo "The element with atomic number $ATOMIC_NUMBER is $NAME ($SYMBOL). It's a $TYPE, with a mass of $ATOMIC_MASS amu. $NAME has a melting point of $MPC celsius and a boiling point of $BPC celsius."
  done
