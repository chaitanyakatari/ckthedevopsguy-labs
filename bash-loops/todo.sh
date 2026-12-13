#!/bin/bash
n=1
while read -r line; do
  echo "$n. $line"
  n=$((n+1))
done < todo
