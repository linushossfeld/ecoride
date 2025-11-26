#!/usr/bin/env zsh

SourceFolder="/Volumes/Uni/Uni/bachelorarbeit/tex"
OutputFile="${SourceFolder}/output.txt"
[[ -e $OutputFile ]] && rm "$OutputFile"

find "$SourceFolder" -type f \( -name '*.tex' -o -name 'literature.bib' \) -print | while IFS= read -r file; do
  relative="${file#$SourceFolder/}"
  printf '----- Pfad: %s -----\n' "$relative" >> "$OutputFile"
  cat "$file" >> "$OutputFile"
  printf '\n' >> "$OutputFile"
done
