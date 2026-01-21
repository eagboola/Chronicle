# Chronicle - Project Command History Tool

Chronicle automatically logs bash commands to a project-specific history file, helping you track commands used during development.

## Overview

Chronicle captures commands executed in project directories and stores them in a `.chronicle` file at the project root. Commands are timestamped and organized by date, providing a searchable history of project-related commands.

## Features

- **Automatic Project Detection**: Detects project roots by looking for `.git/` or `.direnv` markers
- **Non-Intrusive**: Doesn't modify your global bash history
- **Lightweight**: Simple bash functions with no external dependencies
- **Human-Readable Format**: Plain text format that's easy to search with standard Unix tools
- **Date Organization**: Commands grouped by date with clear headers

## Installation

1. **Save `.chronicle.sh` script in your `$HOME` directory.**
  Clone the repository, `github.com/Chronicle`, or download the script, `github.com/Chronicle/chronicle/.chronicle.sh`.
  The important part is the `.chronicle.sh` shell script.
  > [!note] Script Location
  > It's fine if you save this script in another location, just be sure to update the path in your `.bashrc` so the script can be found (see step 2 below).

2. **Add location of `.chronicle.sh` to your `.bashrc`**:

   Adding this script to your `.bashrc` allows the chronicle tool to be used if the file can be found.
   Add this line to your `~/.bashrc` file:

   ```bash
   # Chronicle - Project command history
   if [ -f "$HOME/.chronicle/chronicle.sh" ]; then
       source "$HOME/.chronicle/chronicle.sh"
   fi
   ```

3. **Reload your shell configuration**:

   ```bash
   source ~/.bashrc
   ```

   Or simply start a new terminal session.

## Usage

Once installed, Chronicle works automatically. No manual action is required.

### How It Works

1. Chronicle hooks into bash's `PROMPT_COMMAND` mechanism
2. After each command, it checks if you're in a project directory
3. If in a project (has `.git/` or `.direnv`), it logs the command to `.chronicle`
4. Commands are organized by date with timestamps

### Viewing History

To view your project's command history:

```bash
cat .chronicle
```

Or use standard Unix tools to search:

```bash
# Find all npm commands
grep "npm" .chronicle

# Find commands from a specific date
grep "2024-01-15" .chronicle

# View with less for pagination
less .chronicle
```

### History File Format

The `.chronicle` file uses a simple, readable format:

```
# Chronicle - Command History

## 2024-01-15

[2024-01-15T10:23:45-0500] npm install
[2024-01-15T10:24:12-0500] npm run dev
[2024-01-15T11:45:33-0500] git add .

## 2024-01-16

[2024-01-16T09:15:22-0500] git commit -m "Initial commit"
[2024-01-16T09:20:45-0500] npm test
```

## Project Detection

Chronicle detects project roots by looking for these markers:
- `.git/` directory (Git repository)
- `.direnv` file (direnv configuration)

The tool traverses upward from your current directory until it finds one of these markers or reaches the filesystem root.

## Git Integration

### Automatic Commit Inclusion (Recommended)

Chronicle includes a git pre-commit hook that automatically stages `.chronicle` files when they have changes, ensuring command history is documented alongside code changes.

**Install the hook:**

```bash
# From within a git repository
~/.chronicle/install-hook.sh
```

Or manually:

```bash
# Copy hook to your repository
cp ~/.chronicle/git-hooks/pre-commit .git/hooks/pre-commit
chmod +x .git/hooks/pre-commit
```

Once installed, the hook automatically includes `.chronicle` in commits when it has changes, making the process seamless.

### Manual Git Integration (Alternative)

You can also manually commit `.chronicle` files:

```bash
# Add to repository
git add .chronicle
git commit -m "Add command history"

# Or add to .gitignore if you prefer private histories
echo ".chronicle" >> .gitignore
```

## Troubleshooting

### Commands aren't being logged

1. **Check that the script is loaded**:
   ```bash
   type chronicle_log_command
   ```
   Should show function definition. If not, check your `.bashrc` configuration.

2. **Verify PROMPT_COMMAND is set**:
   ```bash
   echo $PROMPT_COMMAND
   ```
   Should include `chronicle_log_command`.

3. **Check you're in a project directory**:
   Make sure you're in a directory that has `.git/` or `.direnv` marker.

4. **Verify file permissions**:
   Make sure you have write access to the project root directory.

### File not created

- Ensure you're within a project directory (has `.git/` or `.direnv`)
- Check that you have write permissions in the project root
- Verify the script can execute (check for syntax errors)

## Technical Details

### How It Works

1. **PROMPT_COMMAND Hook**: Chronicle uses bash's `PROMPT_COMMAND` variable, which executes before each prompt
2. **Command Capture**: Uses `fc -ln -1` to safely retrieve the last command without triggering expansion
3. **Project Detection**: Traverses directory tree upward looking for project markers
4. **File Writing**: Appends commands to `.chronicle` file with ISO 8601 timestamps

## Git Hook Details

### How the Pre-Commit Hook Works

The pre-commit hook automatically runs before every commit:
1. Checks if `.chronicle` file exists
2. Detects if the file has changes (modified or untracked)
3. Automatically stages the file if changes are detected
4. Allows the commit to proceed normally

This ensures command history is always included when committing code, creating better documentation of the development process.

### Hook Installation Behavior

- **First installation**: Creates a new `pre-commit` hook
- **Existing hook**: Backs up the existing hook and appends the chronicle hook
- **Already installed**: Detects if already installed and skips

### Troubleshooting Git Hooks

**Hook not running:**
- Verify hook is executable: `chmod +x .git/hooks/pre-commit`
- Check hook exists: `ls -la .git/hooks/pre-commit`
- Test manually: `.git/hooks/pre-commit`

**Hook breaking commits:**
- The hook is designed to fail gracefully (never abort commits)
- Check for syntax errors in the hook file
- Review backup file if hook was appended to existing hook

## License

Distributed under MIT License.
