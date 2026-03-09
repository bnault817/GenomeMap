#!/bin/bash
# Setup: 1 project, 2 remotes (GitHub + Salesforce Soma)
# Run from project root: ./setup-dual-remotes.sh

set -e
cd "$(dirname "$0")"

echo "Initializing Git..."
git init

echo "Adding all files..."
git add .

echo "Creating initial commit..."
git commit -m "Initial commit" || true

echo "Setting default branch to main..."
git branch -M main

# Remotes - edit these URLs if your repo names differ
GITHUB_URL="https://github.com/bnault817/GenomeMap.git"
SOMA_URL="https://git.soma.salesforce.com/bnault/GenomeMap.git"

# Remove origin if it existed from a previous setup
git remote remove origin 2>/dev/null || true
git remote remove soma 2>/dev/null || true

echo "Adding remotes..."
git remote add origin "$GITHUB_URL"
git remote add soma "$SOMA_URL"

echo ""
echo "Remotes configured:"
git remote -v
echo ""
echo "Next steps:"
echo "  1. Create the 'GenomeMap' repo on GitHub (if not already): https://github.com/new"
echo "  2. Create the repo on Soma (if not already): https://git.soma.salesforce.com"
echo "  3. Push to both:"
echo "     git push -u origin main"
echo "     git push -u soma main"
echo ""
echo "Later, to push to both after changes:"
echo "     git push origin main && git push soma main"
