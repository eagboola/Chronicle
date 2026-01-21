#!/bin/bash
# Chronicle - Project command history tool
# 
# This script provides functions to automatically log bash commands
# to a project-specific history file (.chronicle) in project root directories.
# 
# The script uses PROMPT_COMMAND hook to capture commands after execution
# and logs them with timestamps organized by date.

# Find project root directory by traversing upward from current directory.
# Looks for project markers: .git/, .direnv, etc.
# Directory containing `.git`, `.direnv`, etc. is `project_root`.
# Return `project_root` path, or empty string if not found
find_project_root() {
    local current_dir="$PWD"

    # Define project root markers
    local markers=(".git" ".direnv")

    # Loop until we find a marker or reach filesystem root
    while [ "$current_dir" != "/" ]; do
        # Check each marker type in the current directory
        for marker in "${markers[@]}"; do
            # Check if marker exists (as file or directory)
            if [ -e "$current_dir/$marker" ]; then
                echo "$current_dir"
                return 0
            fi
        done

        # Move to parent directory
        # Use dirname to get parent, handles edge cases better than string manipulation
        current_dir=$(dirname "$current_dir")
    done

    # No project root found
    echo ""
    return 1
}

# Format and write command to the .chronicle file in project root
# Arguments:
#   $1: project_root - path to project root directory
#   $2: command_text - the command to log
format_and_write_command() {
    local project_root
    project_root="$1"

    local command_text
    command_text="$2"

    local chronicle_file
    chronicle_file="$project_root/.chronicle"

    # Skip if command is empty (shouldn't happen, but safety check)
    [ -z "$command_text" ] && return 0

    # Get current date and timestamp in ISO 8601 format
    local current_date
    current_date=$(date +"%Y-%m-%d")

    local current_timestamp
    current_timestamp=$(date +"%Y-%m-%dT%H:%M:%S%z")

    # Check if file exists and get last date header
    local last_date=""
    if [ -f "$chronicle_file" ]; then
      last_date=$(grep "^## " "$chronicle_file" 2>/dev/null | tail -1 | sed 's/^## //')
        # Extract last date header (lines starting with ##)
        # Use tail -1 to get the most recent date header
    fi
    
    # Add date header if date changed or file is new
    if [ "$current_date" != "$last_date" ]; then
        # Initialize file with header if it doesn't exist
        if [ ! -f "$chronicle_file" ]; then
            echo "# Chronicle - Command History" >> "$chronicle_file" 2>/dev/null || return 1
            echo "" >> "$chronicle_file" 2>/dev/null || return 1
        fi
        
        # Add date header
        echo "## $current_date" >> "$chronicle_file" 2>/dev/null || return 1
        echo "" >> "$chronicle_file" 2>/dev/null || return 1
    fi
    
    # Append command entry with timestamp
    echo "[$current_timestamp] $command_text" >> "$chronicle_file" 2>/dev/null || return 1
    
    return 0
}

# Main hook function called before each prompt via PROMPT_COMMAND
# Captures the last executed command and logs it to .chronicle if within a project
chronicle_log_command() {
    # Get last command from history using fc -ln -1
    # -l: list (don't edit)
    # -n: suppress line numbers
    # -1: get only the last command
    # 2>/dev/null: suppress error messages if history is empty
    local last_command
    last_command=$(fc -ln -1 2>/dev/null | sed 's/^[[:space:]]*//')
    
    # Skip if no command (first prompt, or empty command)
    [ -z "$last_command" ] && return 0
    
    # Skip if command is just whitespace
    if ! echo "$last_command" | grep -q '[^[:space:]]'; then
        return 0
    fi

    # Find project root
    local project_root
    project_root=$(find_project_root)

    # Only log if we're in a project
    [ -z "$project_root" ] && return 0

    # Format and write command to history file
    format_and_write_command "$project_root" "$last_command" 2>/dev/null || true

    # Always return 0 to prevent errors from breaking the shell
    return 0
}

# Set up PROMPT_COMMAND hook
# Append to existing PROMPT_COMMAND if it exists, otherwise set it
if [ -n "$PROMPT_COMMAND" ]; then
    # Check if chronicle_log_command is already in PROMPT_COMMAND
    if [[ "$PROMPT_COMMAND" != *"chronicle_log_command"* ]]; then
        # Append to existing PROMPT_COMMAND
        PROMPT_COMMAND="$PROMPT_COMMAND; chronicle_log_command"
    fi
else
    # Set PROMPT_COMMAND to our function
    PROMPT_COMMAND="chronicle_log_command"
fi
