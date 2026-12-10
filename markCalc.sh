#!/bin/bash
#feature1: calculations by Mark Onyshchenko

calculate()
{
    gradeFile=${1:-./grades.txt}
    gradeValues=()
    weightMode=""

    while IFS=: read -r _ _ percentage letter correct total weight ||
        [[ -n "$percentage$letter$correct$total$weight" ]]; do
        weight=${weight%$'\r'}

        if [[ "$percentage" == "Number" || -z "$percentage$letter$correct$total$weight" ]]; then
            continue
        fi

        if [[ "$weight" == "-" ]]; then
            rowWeight=1
            currentWeightMode="no"
        else
            rowWeight=$weight
            currentWeightMode="yes"
        fi

        if [[ -z "$weightMode" ]]; then
            weightMode=$currentWeightMode
        fi

        if [[ "$percentage" != "-" ]]; then
            gradeValue=$percentage
        elif [[ "$letter" != "-" ]]; then
            case "$letter" in
                A+) gradeValue=98.5 ;;
                A)  gradeValue=93.5 ;;
                B)  gradeValue=85 ;;
                C)  gradeValue=75 ;;
                D)  gradeValue=65 ;;
                F)  gradeValue=29.5 ;;
            esac
        else
            gradeValue=$(awk -v correct="$correct" -v total="$total" \
                'BEGIN { printf "%.6f", correct / total * 100 }')
        fi

        gradeValues+=("$gradeValue:$rowWeight")
    done < "$gradeFile"

    if [[ ${#gradeValues[@]} -eq 0 ]]; then
        average="-"
        letterGrade="-"
        gpa="-"
    else
        results=$(printf '%s\n' "${gradeValues[@]}" | awk -F: -v weighted="$weightMode" '
            {
                total += $1
                weightedTotal += $1 * $2
                weightTotal += $2
            }
            END {
                if (weighted == "yes") {
                    average = weightedTotal / weightTotal
                } else {
                    average = total / NR
                }

                if (average >= 97) {
                    letter = "A+"
                    gpa = 4.0
                } else if (average >= 90) {
                    letter = "A"
                    gpa = 4.0
                } else if (average >= 80) {
                    letter = "B"
                    gpa = 3.0
                } else if (average >= 70) {
                    letter = "C"
                    gpa = 2.0
                } else if (average >= 60) {
                    letter = "D"
                    gpa = 1.0
                } else {
                    letter = "F"
                    gpa = 0.0
                }

                printf "%.2f:%s:%.1f", average, letter, gpa
            }
        ')

        IFS=: read -r average letterGrade gpa <<< "$results"
    fi

    printf '%s:%s:%s\n' \
        "$average" "$letterGrade" "$gpa" > ./results.txt
        clear

    tput cup 10 0; echo "Grades calculated! Please visit the \"Print report\" page to review your results."
    echo ""
}