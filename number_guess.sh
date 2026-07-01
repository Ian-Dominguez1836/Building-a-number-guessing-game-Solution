#!/bin/bash

PSQL="psql --username=freecodecamp --dbname=number_guess -t --no-align -c"
RANDOM=$RANDOM
NUMBER=$(( RANDOM % 1000 + 1 ))
GUESS_CORRECTLY=false
GUESS_COUNTER=0
GAMES_PLAYED=0

echo Enter your username:
read USERNAME

EXIST_USERNAME=$($PSQL "SELECT username FROM users WHERE username='$USERNAME'")

if [[ -z $EXIST_USERNAME ]]
then
  echo "Welcome, $USERNAME! It looks like this is your first time here."
  INSERT_NEW_USER=$($PSQL "INSERT INTO users(username, games_played, best_game) VALUES ('$USERNAME',0,NULL)")
else
  DATA=$($PSQL "SELECT games_played, best_game FROM users WHERE username='$USERNAME'")
  echo "$DATA" | while IFS="|" read GAMES_PLAYED BEST_GAME
  do
    echo "Welcome back, $USERNAME! You have played $GAMES_PLAYED games, and your best game took $BEST_GAME guesses."
  done
fi

echo "Guess the secret number between 1 and 1000:"

while ! $GUESS_CORRECTLY
do
  read GUESS
  if ! [[ $GUESS =~ ^[0-9]+$ ]]
  then
    echo "That is not an integer, guess again:"
  elif (( GUESS > NUMBER ))
  then
    echo "It's lower than that, guess again:"
    ((GUESS_COUNTER++))
  elif (( GUESS < NUMBER ))
  then
    echo "It's higher than that, guess again:"
    ((GUESS_COUNTER++))
  elif (( GUESS == NUMBER ))
  then
    ((GUESS_COUNTER++))
    echo "You guessed it in $GUESS_COUNTER tries. The secret number was $NUMBER. Nice job!"
    IS_NEW_PLAYER=$($PSQL "SELECT games_played FROM users WHERE games_played=0 AND username='$USERNAME'")
    if [[ $IS_NEW_PLAYER == 0 ]]
    then
      ((GAMES_PLAYED++))
      BEST_GUESS=$GUESS_COUNTER
      INSERT_NEW_DATA_USER=$($PSQL "UPDATE users SET games_played=$GAMES_PLAYED, best_game=$BEST_GUESS WHERE username='$USERNAME'")
    else
      BEST_GUESS_DATA=$($PSQL "SELECT best_game FROM users WHERE username='$USERNAME'")
      if [[ $GUESS_COUNTER -lt $BEST_GUESS_DATA ]]
      then
        INSERT_NEW_BEST=$($PSQL "UPDATE users SET best_game=$GUESS_COUNTER WHERE username='$USERNAME'")
      fi
      UPDATE_GAMES_PLAYED=$($PSQL "UPDATE users SET games_played=games_played+1 WHERE username='$USERNAME'")
    fi
    GUESS_CORRECTLY=true
  fi
done
