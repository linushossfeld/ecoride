#!/usr/bin/env zsh

read -r "SourceFolder?Quellordner: "
OutputFile="${SourceFolder}/output.txt"
[[ -e $OutputFile ]] && rm "$OutputFile"

find "$SourceFolder" \
  -type d -name node_modules -prune -o \
  \( -name 'package-lock.json' -o -name 'npm-shrinkwrap.json' -o -name 'yarn.lock' -o -name 'pnpm-lock.yaml' -o -name '.DS_Store' \) -prune -o \
  \( -name '*.json' ! -name 'package.json' \) -prune -o \
  -type f -print | while IFS= read -r file; do
    relative="${file#$SourceFolder/}"
    printf '----- Pfad: %s -----\n' "$relative" >> "$OutputFile"
    cat "$file" >> "$OutputFile"
    printf '\n' >> "$OutputFile"
done
