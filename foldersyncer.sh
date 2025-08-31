#!/bin/bash

# Prompt user for source directory
echo "Enter the source directory path (directory to sync FROM):"
echo "Example: /Users/username/Documents/my folder/"
read -p "Source directory: " -r SOURCE_DIR
# Check if source directory exists
if [ ! -d "$SOURCE_DIR" ]; then
    echo "Error: Source directory '$SOURCE_DIR' does not exist or is not accessible."
    exit 0
fi

# Prompt user for target directory
echo ""
echo "Enter the target directory path (directory to sync TO):"
echo "Example: /Users/username/Backup/my folder/"
read -p "Target directory: " -r TARGET_DIR
# Check if target directory exists
if [ ! -d "$TARGET_DIR" ]; then
    echo "Error: Target directory '$TARGET_DIR' does not exist or is not accessible."
    exit 0
fi

# Dry run first to see what would be changed
echo "Performing dry run to show what changes will be made:"
DRY_RUN_OUTPUT=$(rsync -av --delete --dry-run "$SOURCE_DIR" "$TARGET_DIR")
echo "$DRY_RUN_OUTPUT"

# Check if folders are already in sync
if [ -z "$(echo "$DRY_RUN_OUTPUT" | grep -v '^sending incremental file list$' | grep -v '^sent .* bytes' | grep -v '^total size is' | grep -v '^$')" ]; then
    echo ""
    echo "Both folders are already in sync. No changes needed."
    exit 0
fi

# Ask user for confirmation before running comprehensive sync
echo "Source directory: $SOURCE_DIR"
echo "Target directory: $TARGET_DIR"
echo ""
echo "This will perform a comprehensive sync that:"
echo "- Copies new/changed files from source to target"
echo "- Deletes files in target that don't exist in source"
echo ""
read -p "Are you sure you want to proceed? (y/N): " -n 1 -r
echo

if [[ ! $REPLY =~ ^[Yy]$ ]]; then
    echo "Sync cancelled by user."
    exit 0
else
    read -p "Choose what type of sync you want to perform (1: Add only, 2: Add and Remove): " -n 1 -r
    echo
    # Perform the comprehensive sync
    if [[ $REPLY = "1" ]]; then
        echo "Starting comprehensive sync without deletion..."
        rsync -av "$SOURCE_DIR" "$TARGET_DIR"
        echo "Sync completed successfully!"
    elif [[ $REPLY = "2" ]]; then
        echo "Starting comprehensive sync including deletion..."
        rsync -av --delete "$SOURCE_DIR" "$TARGET_DIR"
        echo "Sync completed successfully!"
    else
        echo "Invalid option selected. You must select either 1 or 2."
        echo "Sync process was cancelled before starting!"
        exit 0
    fi
fi