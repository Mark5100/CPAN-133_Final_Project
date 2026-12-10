#!/bin/bash
#feature2: Data Input by Darren
check_number()
{
   valid=n
   digits=`echo $1 | egrep '^[0-9]+$'`
   if [ -n "$digits" ]
   then
      if [ $1 -le $2 ]
      then
         valid=y
      fi
   fi
}
read_number()
{
   valid=n
   while [ "$valid" = n ]
   do
      echo -n "Enter $1: "
      read number
      check_number "$number" $2
      if [ "$valid" = n ]
      then
         echo "Invalid input. Try again."
      fi
   done
}
read_letter()
{
   valid=n
   while [ "$valid" = n ]
   do
      echo -n "Enter letter grade (A+, A, B, C, D, F): "
      read letter
      letter=`echo $letter | tr '[:lower:]' '[:upper:]'`
      case "$letter" in
         "A+") valid=y ;;
         [ABCDF]) valid=y ;;
         *) echo "Invalid input. Try again." ;;
      esac
   done
}
add_grades()
{
   clear
   echo -n "Enter student ID: "
   read id
   echo -n "Enter student name: "
   read name
   name=`echo $name | tr -d ':'`
   digits=`echo $id | egrep '^[0-9]+$'`
   if [ -z "$digits" -o -z "$name" ]
   then
      echo "ID must be a number and name cannot be empty."
      return
   fi
   format=""
   while [ -z "$format" ]
   do
      echo -n "Grade format (N)umber, (L)etter, (C)orrect out of total: "
      read choice
      case "$choice" in
         [Nn]) format=N ;;
         [Ll]) format=L ;;
         [Cc]) format=C ;;
         *) echo "Invalid format. Try again." ;;
      esac
   done
   weighted=""
   while [ "$weighted" != y -a "$weighted" != n ]
   do
      echo -n "Use weights? (y/n): "
      read weighted
   done
   more=y
   while [ "$more" = y ]
   do
      num=-
      letter=-
      correct=-
      total=-
      weight=-
      case $format in
         N) read_number "grade (0-100)" 100
            num=$number ;;
         L) read_letter ;;
         C) total=0
            while [ $total -eq 0 ]
            do
               read_number "total marks (1-1000)" 1000
               total=$number
            done
            read_number "correct marks (0-$total)" $total
            correct=$number ;;
      esac
      if [ "$weighted" = y ]
      then
         read_number "weight (0-100)" 100
         weight=$number
      fi
      echo "$id:$name:$num:$letter:$correct:$total:$weight" >> $datafile
      echo -n "Add another grade? (y/n): "
      read more
   done
   sort -t: -k 1 $datafile > temp_file
   mv temp_file $datafile
   echo "Grades saved to $datafile."
}
