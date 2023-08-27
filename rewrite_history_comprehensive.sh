#!/bin/bash

# Comprehensive script to completely rewrite git history
# This will replace all references to old repository names and usernames

set -e  # Exit on any error

echo "=========================================="
echo "Git History Rewrite Script"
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

# Function to replace text in files
replace_in_files() {
    local pattern="$1"
    local replacement="$2"
    local file_pattern="$3"
    
    echo "Replacing '$pattern' with '$replacement' in $file_pattern files..."
    
    # Use find and sed to replace text
    if [[ "$OSTYPE" == "darwin"* ]]; then
        # macOS
        find . -type f -name "$file_pattern" -exec sed -i "" "s|$pattern|$replacement|g" {} \;
    else
        # Linux
        find . -type f -name "$file_pattern" -exec sed -i "s|$pattern|$replacement|g" {} \;
    fi
}

# First pass: Replace repository URLs and references
echo "Starting first pass: Repository references..."
git filter-branch --tree-filter '
    # Replace repository URLs
    find . -type f -name "*.json" -exec sed -i "" "s|github:Uniswap/web3-react|github:withloue/web3-react-hooks|g" {} \;
    find . -type f -name "*.json" -exec sed -i "" "s|Uniswap/web3-react|withloue/web3-react-hooks|g" {} \;
    
    # Replace in markdown files
    find . -type f -name "*.md" -exec sed -i "" "s|github:Uniswap/web3-react|github:withloue/web3-react-hooks|g" {} \;
    find . -type f -name "*.md" -exec sed -i "" "s|Uniswap/web3-react|withloue/web3-react-hooks|g" {} \;
    
    # Replace in CI files
    find . -type f -name "*.yml" -exec sed -i "" "s|Uniswap/web3-react|withloue/web3-react-hooks|g" {} \;
    find . -type f -name "*.yaml" -exec sed -i "" "s|Uniswap/web3-react|withloue/web3-react-hooks|g" {} \;
    
    # Replace in source files
    find . -type f \( -name "*.js" -o -name "*.ts" -o -name "*.tsx" \) -exec sed -i "" "s|Uniswap/web3-react|withloue/web3-react-hooks|g" {} \;
' --tag-name-filter cat -- --all

# Second pass: Replace package names
echo "Starting second pass: Package names..."
git filter-branch --tree-filter '
    # Replace @web3-react with @web3-react-hooks in package.json files
    find . -type f -name "package.json" -exec sed -i "" "s|@web3-react|@web3-react-hooks|g" {} \;
    
    # Replace web3-react with web3-react-hooks in package.json files
    find . -type f -name "package.json" -exec sed -i "" "s|"web3-react"|"web3-react-hooks"|g" {} \;
    
    # Replace in source files
    find . -type f \( -name "*.ts" -o -name "*.tsx" -o -name "*.js" \) -exec sed -i "" "s|@web3-react|@web3-react-hooks|g" {} \;
    
    # Replace in markdown files
    find . -type f -name "*.md" -exec sed -i "" "s|@web3-react|@web3-react-hooks|g" {} \;
' --tag-name-filter cat -- --all

# Third pass: Replace Uniswap references
echo "Starting third pass: Uniswap references..."
git filter-branch --tree-filter '
    # Replace @uniswap with @withloue
    find . -type f \( -name "*.js" -o -name "*.ts" -o -name "*.tsx" \) -exec sed -i "" "s|@uniswap|@withloue|g" {} \;
    
    # Replace Uniswap organization references
    find . -type f \( -name "*.js" -o -name "*.ts" -o -name "*.tsx" -o -name "*.md" \) -exec sed -i "" "s|Uniswap|withloue|g" {} \;
' --tag-name-filter cat -- --all

# Fourth pass: Replace author information
echo "Starting fourth pass: Author information..."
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

# Verify the changes
echo ""
echo "Verifying changes..."
echo "Checking for remaining old references..."

# Check for any remaining old references
if grep -r "Uniswap" . --exclude-dir=.git --exclude=rewrite_history*.sh 2>/dev/null; then
    echo "Warning: Found remaining references to 'Uniswap'"
else
    echo "✓ No remaining references to 'Uniswap' found"
fi

if grep -r "github:Uniswap" . --exclude-dir=.git --exclude=rewrite_history*.sh 2>/dev/null; then
    echo "Warning: Found remaining references to 'github:Uniswap'"
else
    echo "✓ No remaining references to 'github:Uniswap' found"
fi

if grep -r "@web3-react" . --exclude-dir=.git --exclude=rewrite_history*.sh 2>/dev/null; then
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
echo ""
echo "Current git status:"
git status --short
