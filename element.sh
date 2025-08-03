#!/bin/bash

# PSQL variable for database queries
PSQL="psql --username=freecodecamp --dbname=periodic_table -t --no-align -c"

# Check if argument is provided
if [[ -z $1 ]]
then
  echo "Please provide an element as an argument."
  exit
fi

# Function to get element info
get_element_info() {
  local query_condition=$1
  
  # Query to get element information
  ELEMENT_INFO=$($PSQL "SELECT e.atomic_number, e.name, e.symbol, t.type, p.atomic_mass, p.melting_point_celsius, p.boiling_point_celsius FROM elements e INNER JOIN properties p ON e.atomic_number = p.atomic_number INNER JOIN types t ON p.type_id = t.type_id WHERE $query_condition")
  
  if [[ -z $ELEMENT_INFO ]]
  then
    echo "I could not find that element in the database."
  else
    echo "$ELEMENT_INFO" | while IFS="|" read ATOMIC_NUMBER NAME SYMBOL TYPE ATOMIC_MASS MELTING_POINT BOILING_POINT
    do
      echo "The element with atomic number $ATOMIC_NUMBER is $NAME ($SYMBOL). It's a $TYPE, with a mass of $ATOMIC_MASS amu. $NAME has a melting point of $MELTING_POINT celsius and a boiling point of $BOILING_POINT celsius."
    done
  fi
}

# Check if argument is a number (atomic number)
if [[ $1 =~ ^[0-9]+$ ]]
then
  get_element_info "e.atomic_number = $1"
# Check if argument is 1-2 characters (symbol)
elif [[ $1 =~ ^[A-Za-z]{1,2}$ ]]
then
  get_element_info "e.symbol = '$1'"
# Otherwise treat as name
else
  get_element_info "e.name = '$1'"
fi
