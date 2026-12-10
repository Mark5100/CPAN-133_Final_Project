#!/bin/bash
#feature2: data output by Mark Onyshchenko

display()
{
    gradesFile=${1:-./grades.txt}
    resultsFile=${2:-./results.txt}
    studentId=""
    studentName=""
    gradeNumber=0
    line=8
    gradeRow=""
    gradeRows=()
    average=""
    letterGrade=""
    gpa=""
    id=""
    name=""
    number=""
    letter=""
    correct=""
    total=""
    weight=""
    gradeValue=""

    while IFS=: read -r id name number letter correct total weight ||
        [[ -n "$id$name$number$letter$correct$total$weight" ]]; do
        weight=${weight%$'\r'}
        if [[ "$id" == "ID" || -z "$id$name$number$letter$correct$total$weight" ]]; then
            continue
        fi

        if [[ -z "$studentId" ]]; then
            studentId=$id
            studentName=$name
        fi

        if [[ "$number" != "-" && -n "$number" ]]; then
            gradeValue=$number
        elif [[ "$letter" != "-" && -n "$letter" ]]; then
            gradeValue=$letter
        elif [[ "$correct" != "-" && -n "$correct" &&
                "$total" != "-" && -n "$total" ]]; then
            gradeValue="$correct/$total"
        else
            gradeValue=""
        fi

        gradeNumber=$((gradeNumber + 1))
        if [[ "$weight" != "-" && -n "$weight" ]]; then
            gradeRows+=("Grade $gradeNumber: $gradeValue | Weight: $weight")
        else
            gradeRows+=("Grade $gradeNumber: $gradeValue")
        fi
    done < "$gradesFile"

    IFS=: read -r average letterGrade gpa < "$resultsFile"
    gpa=${gpa%$'\r'}

    clear
    tput cup 3 18; echo "Grade report"
    tput cup 4 12; echo "========================"
    tput cup 5 12; echo "Student name: $studentName"
    tput cup 6 12; echo "Student ID: $studentId"
    tput cup 7 12; echo "========================"
    for gradeRow in "${gradeRows[@]}"; do
        tput cup "$line" 12
        echo "$gradeRow"
        line=$((line + 1))
    done
    tput cup "$line" 12; echo "========================"
    line=$((line + 1))
    tput cup "$line" 12; echo "Average: $average"
    line=$((line + 1))
    tput cup "$line" 12; echo "Letter grade: $letterGrade"
    line=$((line + 1))
    tput cup "$line" 12; echo "GPA: $gpa"
    
    echo "" 
}