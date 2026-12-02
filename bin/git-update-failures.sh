#!/bin/bash
# Script to extract all failed paths from the output of the git-update.sh

# Confirm some paths were provided
if [[ $# == 0 ]]; then
  echo "Usage: $0 path..." >&2
  exit 1
fi;

# Extract failures from the specified files
awk '
  # Match the start of an update
  /^\// {
    # Store the path to report on problems
    a = $0
  }

  # Match a problem
  /^(error|fatal):/ {
    if (a != "") {
      # Output the previously stored path
      print a
      a = ""
    }
  }
' "$@"
