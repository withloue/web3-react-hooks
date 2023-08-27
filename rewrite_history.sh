#!/bin/bash

# Script to completely rewrite git history
# This will replace all references to old repository names and usernames

echo "Starting git history rewrite..."
echo "This will completely rewrite the entire git history!"
echo "Make sure you have a backup of your repository!"
echo ""

# Check if we're in a git repository
if ! git rev-parse --git-dir > /dev/null 2>&1; then
    echo "Error: Not in a git repository"
    exit 1
fi

# Create a backup branch
echo "Creating backup branch..."
git branch backup-before-rewrite

# Remove all remote references
echo "Removing remote references..."
git remote remove origin 2>/dev/null || true

# Use git filter-branch to rewrite all commits
echo "Rewriting git history (this may take a while)..."

# Replace all occurrences of "Uniswap" with "withloue"
git filter-branch --tree-filter '
    find . -type f -name "*.json" -exec sed -i "" "s/github:Uniswap\/web3-react/github:withloue\/web3-react-hooks/g" {} \;
    find . -type f -name "*.js" -exec sed -i "" "s/@uniswap/@withloue/g" {} \;
    find . -type f -name "*.ts" -exec sed -i "" "s/@uniswap/@withloue/g" {} \;
    find . -type f -name "*.tsx" -exec sed -i "" "s/@uniswap/@withloue/g" {} \;
    find . -type f -name "*.md" -exec sed -i "" "s/github:Uniswap\/web3-react/github:withloue\/web3-react-hooks/g" {} \;
    find . -type f -name "*.md" -exec sed -i "" "s/Uniswap\/web3-react/withloue\/web3-react-hooks/g" {} \;
    find . -type f -name "*.yml" -exec sed -i "" "s/Uniswap\/web3-react/withloue\/web3-react-hooks/g" {} \;
    find . -type f -name "*.yaml" -exec sed -i "" "s/Uniswap\/web3-react/withloue\/web3-react-hooks/g" {} \;
    find . -type f -name "*.js" -exec sed -i "" "s/Uniswap\/web3-react/withloue\/web3-react-hooks/g" {} \;
    find . -type f -name "*.ts" -exec sed -i "" "s/Uniswap\/web3-react/withloue\/web3-react-hooks/g" {} \;
    find . -type f -name "*.tsx" -exec sed -i "" "s/Uniswap\/web3-react/withloue\/web3-react-hooks/g" {} \;
' --tag-name-filter cat -- --all

# Replace all occurrences of "web3-react" with "web3-react-hooks" in package names and descriptions
git filter-branch --tree-filter '
    find . -type f -name "package.json" -exec sed -i "" "s/@web3-react/@web3-react-hooks/g" {} \;
    find . -type f -name "package.json" -exec sed -i "" "s/"web3-react"/"web3-react-hooks"/g" {} \;
    find . -type f -name "*.md" -exec sed -i "" "s/@web3-react/@web3-react-hooks/g" {} \;
    find . -type f -name "*.ts" -exec sed -i "" "s/@web3-react/@web3-react-hooks/g" {} \;
    find . -type f -name "*.tsx" -exec sed -i "" "s/@web3-react/@web3-react-hooks/g" {} \;
    find . -type f -name "*.js" -exec sed -i "" "s/@web3-react/@web3-react-hooks/g" {} \;
' --tag-name-filter cat -- --all

# Replace author information
git filter-branch --env-filter '
    export GIT_AUTHOR_NAME="withloue"
    export GIT_AUTHOR_EMAIL="withloue@example.com"
    export GIT_COMMITTER_NAME="withloue"
    export GIT_COMMITTER_EMAIL="withloue@example.com"
' --tag-name-filter cat -- --all

# Clean up the filter-branch backup
echo "Cleaning up filter-branch backup..."
git for-each-ref --format="%(refname)" refs/original/ | xargs -n 1 git update-ref -d

# Force garbage collection
echo "Running garbage collection..."
git reflog expire --expire=now --all
git gc --prune=now --aggressive

echo ""
echo "Git history rewrite completed!"
echo "All references to old repository names have been replaced."
echo ""
echo "Next steps:"
echo "1. Add your new remote: git remote add origin https://github.com/withloue/web3-react-hooks.git"
echo "2. Force push to new repository: git push -f origin main"
echo "3. Delete the backup branch if everything looks good: git branch -D backup-before-rewrite"
echo ""
echo "WARNING: This has completely rewritten your git history!"
echo "Make sure to coordinate with any collaborators before pushing."
