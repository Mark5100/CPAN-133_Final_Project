#!/bin/bash
#feature1: Menu Terminal by Darren
if [ $# -eq 0 ]
then
   datafile=grades.txt
else
   datafile=$1
fi
touch $datafile
. ./feature2.sh
pause()
{
   echo -n "Press Enter to continue: "
   read key
}
loop=y
while [ "$loop" = y ]
do
   clear
   tput cup 3 12; echo "Student Grade Calculator"
   tput cup 4 12; echo "========================"
   tput cup 6 9; echo "A - Add Grades"
   tput cup 7 9; echo "V - View Grades File"
   tput cup 8 9; echo "C - Calculate Grades"
   tput cup 9 9; echo "R - Print Report"
   tput cup 10 9; echo "Q - Quit: "
   tput cup 10 19
   read choice || continue
   case $choice in
      [Aa]) add_grades; pause ;;
      [Vv]) less $datafile ;;
      [Cc]) echo "Mark's calculations go here"; pause ;;
      [Rr]) echo "Mark's output goes here"; pause ;;
      [Qq]) loop=n ;;
      *) echo "Invalid choice"; pause ;;
   esac
done
