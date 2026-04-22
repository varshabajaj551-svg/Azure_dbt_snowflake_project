#!/bin/bash
set -e

echo "Starting dbt container..."

# Check dbt version
dbt --version

# Run dependencies (if you have packages.yml)
dbt deps

# Evaluate arguments passed into the container
if [ $# -eq 0 ]; then
  echo "No arguments provided. Running default: dbt run"
  dbt run --profiles-dir .
else
  echo "Running custom command: dbt $*"
  dbt "$@" --profiles-dir .
fi
