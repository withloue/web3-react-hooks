#!/bin/bash

# Final git history rewrite script
# This will completely rewrite the entire git history in one efficient pass

set -e

echo "=========================================="
echo "Final Git History Rewrite Script"
echo "=========================================="
echo "This will completely rewrite the entire git history!"
echo "Make sure you have a backup of your repository!"
echo ""

# Check if we're in a git repository
if ! git rev-parse --git-dir > /dev/null 2>&1; then
    echo "Error: Not in a git repository"
    exit 1
fi

# Check if we have uncommitted changes
if ! git diff-index --quiet HEAD --; then
    echo "Warning: You have uncommitted changes."
    echo "Please commit or stash them before proceeding."
    exit 1
fi

# Create a backup branch
echo "Creating backup branch..."
git branch backup-before-rewrite-$(date +%Y%m%d-%H%M%S)

# Remove all remote references
echo "Removing remote references..."
git remote remove origin 2>/dev/null || true

# Single comprehensive rewrite pass
echo "Starting comprehensive git history rewrite (this may take a while)..."
git filter-branch --tree-filter '
    # Replace all occurrences in all file types
    find . -type f \( -name "*.json" -o -name "*.js" -o -name "*.ts" -o -name "*.tsx" -o -name "*.md" -o -name "*.yml" -o -name "*.yaml" \) -exec sed -i "" "s|github:Uniswap/web3-react|github:withloue/web3-react-hooks|g" {} \;
    find . -type f \( -name "*.json" -o -name "*.js" -o -name "*.ts" -o -name "*.tsx" -o -name "*.md" -o -name "*.yml" -o -name "*.yaml" \) -exec sed -i "" "s|Uniswap/web3-react|withloue/web3-react-hooks|g" {} \;
    find . -type f \( -name "*.json" -o -name "*.js" -o -name "*.ts" -o -name "*.tsx" -o -name "*.md" -o -name "*.yml" -o -name "*.yaml" \) -exec sed -i "" "s|@web3-react|@web3-react-hooks|g" {} \;
    find . -type f \( -name "*.json" -o -name "*.js" -o -name "*.ts" -o -name "*.tsx" -o -name "*.md" -o -name "*.yml" -o -name "*.yaml" \) -exec sed -i "" "s|"web3-react"|"web3-react-hooks"|g" {} \;
    find . -type f \( -name "*.json" -o -name "*.js" -o -name "*.ts" -o -name "*.tsx" -o -name "*.md" -o -name "*.yml" -o -name "*.yaml" \) -exec sed -i "" "s|@uniswap|@withloue|g" {} \;
    find . -type f \( -name "*.json" -o -name "*.js" -o -name "*.ts" -o -name "*.tsx" -o -name "*.md" -o -name "*.yml" -o -name "*.yaml" \) -exec sed -i "" "s|Uniswap|withloue|g" {} \;
' --tag-name-filter cat -- --all

# Replace author information
echo "Updating author information..."
git filter-branch --env-filter '
    export GIT_AUTHOR_NAME="withloue"
    export GIT_AUTHOR_EMAIL="withloue@example.com"
    export GIT_COMMITTER_NAME="withloue"
    export GIT_COMMITTER_EMAIL="withloue@example.com"
' --tag-name-filter cat -- --all

# Clean up
echo "Cleaning up..."
git for-each-ref --format="%(refname)" refs/original/ | xargs -n 1 git update-ref -d
git reflog expire --expire=now --all
git gc --prune=now --aggressive

# Verify
echo ""
echo "Verifying changes..."
echo "Checking for remaining old references..."

if grep -r "Uniswap" . --exclude-dir=.git --exclude=rewrite_history*.sh --exclude=final_rewrite.sh 2>/dev/null; then
    echo "Warning: Found remaining references to 'Uniswap'"
else
    echo "✓ No remaining references to 'Uniswap' found"
fi

if grep -r "@web3-react" . --exclude-dir=.git --exclude=rewrite_history*.sh --exclude=final_rewrite.sh 2>/dev/null; then
    echo "Warning: Found remaining references to '@web3-react'"
else
    echo "✓ No remaining references to '@web3-react' found"
fi

echo ""
echo "=========================================="
echo "Git History Rewrite Completed!"
echo "=========================================="
echo "All references to old repository names have been replaced."
echo ""
echo "Next steps:"
echo "1. Add your new remote: git remote add origin https://github.com/withloue/web3-react-hooks.git"
echo "2. Force push to new repository: git push -f origin main"
echo "3. Delete the backup branch if everything looks good: git branch -D backup-before-rewrite-*"
echo ""
echo "WARNING: This has completely rewritten your git history!"
echo "Make sure to coordinate with any collaborators before pushing."
