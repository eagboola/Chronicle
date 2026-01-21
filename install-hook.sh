#!/bin/bash
# Chronicle Git Hook Installer
# Installs the pre-commit hook in the current git repository

set -e

# Check if we're in a git repository
if ! git rev-parse --git-dir > /dev/null 2>&1; then
    echo "Error: Not in a git repository"
    echo "Please run this command from within a git repository"
    exit 1
fi

# Get paths
hook_dir="$(git rev-parse --git-dir)/hooks"
hook_file="$hook_dir/pre-commit"
source_hook="$HOME/.chronicle/git-hooks/pre-commit"

# Check if source hook exists
if [ ! -f "$source_hook" ]; then
    echo "Error: Chronicle hook not found at $source_hook"
    exit 1
fi

# Create hooks directory if it doesn't exist
mkdir -p "$hook_dir"

# Check if pre-commit hook already exists
if [ -f "$hook_file" ]; then
    # Check if it's already the chronicle hook or contains chronicle code
    if grep -q "Chronicle pre-commit hook" "$hook_file" 2>/dev/null; then
        echo "Chronicle pre-commit hook is already installed"
        exit 0
    fi
    
    # Backup existing hook
    backup_file="${hook_file}.backup.$(date +%Y%m%d_%H%M%S)"
    echo "Backing up existing pre-commit hook to: $backup_file"
    cp "$hook_file" "$backup_file"
    
    # Append chronicle hook to existing hook
    echo "" >> "$hook_file"
    echo "# Chronicle pre-commit hook (appended)" >> "$hook_file"
    cat "$source_hook" >> "$hook_file"
    echo "Chronicle pre-commit hook appended to existing hook"
else
    # Install as new hook
    cp "$source_hook" "$hook_file"
    echo "Chronicle pre-commit hook installed"
fi

# Make sure hook is executable
chmod +x "$hook_file"

echo "Installation complete!"
echo ""
echo "The hook will automatically stage .chronicle files when they have changes."
echo "Test it by making a commit after running some commands."
