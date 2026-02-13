#!/bin/bash
PSQL="psql --username=freecodecamp --dbname=number_guess -t --no-align -c"

echo -e "\nEnter your username:"
read USERNAME

USER_ID=$($PSQL "SELECT user_id FROM users WHERE username='$USERNAME'")
if [[ ! -z $USER_ID ]]
then
  GAMES_PLAYED=$($PSQL "SELECT games_played FROM users WHERE user_id=$USER_ID")
  BEST_GAME=$($PSQL "SELECT best_game FROM users WHERE user_id=$USER_ID")
  echo -e "Welcome back, $USERNAME! You have played $GAMES_PLAYED games, and your best game took $BEST_GAME guesses."
else
  echo -e "Welcome, $USERNAME! It looks like this is your first time here."
  INSERT_USERNAME=$($PSQL "INSERT INTO users(username) VALUES('$USERNAME')")
  USER_ID=$($PSQL "SELECT user_id FROM users WHERE username='$USERNAME'")
fi


#Add username to database

GUESS_NUMBER=$(( $RANDOM%1000 +1 ))
echo $GUESS_NUMBER
TEST=0
NUMBER_OF_TRY=0
echo -e "Guess the secret number between 1 and 1000:"
while [[ $TEST -eq 0 ]]
do
  read GUESS
  if [[ $GUESS =~ ^[0-9]+$ ]]
  then
    if [[ $GUESS -lt $GUESS_NUMBER ]]
    then
      let NUMBER_OF_TRY++
      echo -e "It's higher than that, guess again:"
    elif [[ $GUESS -gt $GUESS_NUMBER ]]
    then
      let NUMBER_OF_TRY++
      echo -e "It's lower than that, guess again:"
    else
      let NUMBER_OF_TRY++
      TEST=1
  fi
  else
    echo -e "That is not an integer, guess again:"
  fi
done

RETURN=$($PSQL "UPDATE users SET games_played=($GAMES_PLAYED+1) WHERE user_id=$USER_ID")
if [[ $BEST_GAME -eq 0 ]]
then
  RETURN=$($PSQL "UPDATE users SET best_game=$NUMBER_OF_TRY WHERE user_id=$USER_ID")
elif [[ $NUMBER_OF_TRY -lt $BEST_GAME ]]
then
  RETURN=$($PSQL "UPDATE users SET best_game=$NUMBER_OF_TRY WHERE user_id=$USER_ID")
fi
echo -e "You guessed it in $NUMBER_OF_TRY tries. The secret number was $GUESS_NUMBER. Nice job!"
