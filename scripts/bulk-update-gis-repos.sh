#!/bin/bash

# ============================================
# CONFIGURATION VARIABLES - Edit these as needed
# ============================================

# Branch name for the new changes
BRANCH_NAME="chore/add-gitstream-auto-approve-merge-labels"

# Source directory (copy from)
SOURCE_DIR="$(pwd)/gis-infrastrcture-v1/.cm/gitstream.cm"

# Destination directory (copy to) - relative to repo root
DEST_DIR=".cm/"

# Git commit message
COMMIT_MESSAGE="chore(gitstream): add auto-approve & auto-merge labels"

# Pull Request details
PR_TITLE="chore(gitstream): add auto-approve & auto-merge labels"
PR_BODY="Update gitstream to have labels for auto approve and merge to be used as needed.

Please review the changes."

# Optional labels for PR (comma-separated, leave empty if not needed)
# Example: "auto-approve,auto-merge" or ""
PR_LABELS=""

# Repositories to ignore (leave empty to process all)
# Example: IGNORE_REPOS=("gis-demo-repo" "gis-test-repo")
IGNORE_REPOS=("gis-demo-repo" "gis-infrastructure-v1")

# Select specific repositories to process (leave empty to process all)
# Example: SELECT_REPOS=("gis-gateway" "gis-landing-zone")
# SELECT_REPOS=("gis-business-unit-data" "gis-data-bridge" "gis-gateway" "gis-go-utils-v1" "gis-inventory-audit-tool" "gis-landing-zone" "gis-mock-consumer" "gis-snapshot-analyser" "gis-snapshot-ingestor" "gis-stock-level-publisher")
SELECT_REPOS=()

# Interactive mode - prompt for confirmation before risky operations
# Set to true to enable confirmations, false to run automatically
INTERACTIVE_MODE=false

# ============================================
# SCRIPT LOGIC - Generally no need to edit below
# ============================================

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Base directory (where this script is located)
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# Counter for statistics
TOTAL_REPOS=0
PROCESSED_REPOS=0
SKIPPED_REPOS=0
FAILED_REPOS=0

# Array to store PR URLs
declare -a PR_URLS

# Array to store failed repository names
declare -a FAILED_REPO_NAMES

# Function to ask for confirmation
ask_confirmation() {
    local message="$1"
    
    if [ "$INTERACTIVE_MODE" = false ]; then
        return 0
    fi
    
    echo -e "${YELLOW}${message}${NC}"
    read -p "Continue? (y/n): " -n 1 -r
    echo
    if [[ ! $REPLY =~ ^[Yy]$ ]]; then
        return 1
    fi
    return 0
}

echo -e "${BLUE}========================================${NC}"
echo -e "${BLUE}GIS Repository Bulk Update Script${NC}"
echo -e "${BLUE}========================================${NC}"
echo ""
echo -e "${BLUE}Configuration:${NC}"
echo -e "  Branch: ${GREEN}${BRANCH_NAME}${NC}"
echo -e "  Source: ${GREEN}${SOURCE_DIR}${NC}"
echo -e "  Destination: ${GREEN}${DEST_DIR}${NC}"
echo -e "  Commit: ${GREEN}${COMMIT_MESSAGE}${NC}"
echo -e "  PR Title: ${GREEN}${PR_TITLE}${NC}"
if [ -n "$PR_LABELS" ]; then
    echo -e "  PR Labels: ${GREEN}${PR_LABELS}${NC}"
fi
if [ ${#IGNORE_REPOS[@]} -gt 0 ]; then
    echo -e "  Ignoring: ${YELLOW}${IGNORE_REPOS[*]}${NC}"
fi
if [ ${#SELECT_REPOS[@]} -gt 0 ]; then
    echo -e "  Selected: ${YELLOW}${SELECT_REPOS[*]}${NC}"
fi
echo ""

# Check if source file/directory exists
if [ ! -e "$SOURCE_DIR" ]; then
    echo -e "${RED}Error: Source file/directory does not exist: ${SOURCE_DIR}${NC}"
    exit 1
fi

# Check if gh CLI is installed
if ! command -v gh &> /dev/null; then
    echo -e "${RED}Error: GitHub CLI (gh) is not installed${NC}"
    echo -e "${YELLOW}Install it from: https://cli.github.com/${NC}"
    exit 1
fi

# Function to process a single repository
process_repo() {
    local repo_path="$1"
    local repo_name=$(basename "$repo_path")

    echo -e "\n${BLUE}================================================${NC}"
    echo -e "${BLUE}Processing: ${repo_name}${NC}"
    echo -e "${BLUE}================================================${NC}"

    cd "$repo_path" || {
        echo -e "${RED}Error: Could not enter directory ${repo_path}${NC}"
        return 1
    }

    # Check if it's a git repository
    if [ ! -d ".git" ]; then
        echo -e "${YELLOW}Skipping: Not a git repository${NC}"
        return 2
    fi

    # Check if repository is clean
    if [ -n "$(git status --porcelain)" ]; then
        echo -e "${YELLOW}⚠ Repository is NOT clean - has uncommitted changes${NC}"
        echo -e "${YELLOW}Please commit or stash changes first:${NC}"
        git status --short
        return 2
    fi

    echo -e "${GREEN}✓ Repository is clean${NC}"

    # Get current branch
    current_branch=$(git branch --show-current)

    # Ensure we're on main branch
    if [ "$current_branch" != "main" ]; then
        echo -e "${YELLOW}Currently on branch: ${current_branch}${NC}"
        echo -e "${BLUE}Switching to main branch...${NC}"
        git checkout main || {
            echo -e "${RED}Error: Could not checkout main branch${NC}"
            return 1
        }
    fi

    echo -e "${GREEN}✓ On main branch${NC}"

    # Pull latest updates
    echo -e "${BLUE}Pulling latest updates...${NC}"
    git pull || {
        echo -e "${RED}Error: Could not pull latest changes${NC}"
        return 1
    }

    echo -e "${GREEN}✓ Pulled latest updates${NC}"

    # Delete existing branch if it exists (local and remote)
    echo -e "${BLUE}Checking for existing branch: ${BRANCH_NAME}${NC}"
    
    # Delete local branch if it exists
    if git show-ref --verify --quiet refs/heads/$BRANCH_NAME; then
        echo -e "${YELLOW}Local branch exists${NC}"
        if ! ask_confirmation "⚠  Delete local branch '${BRANCH_NAME}'?"; then
            echo -e "${RED}Aborted by user${NC}"
            return 2
        fi
        git branch -D "$BRANCH_NAME" 2>/dev/null
    fi
    
    # Delete remote branch if it exists
    if git ls-remote --exit-code --heads origin "$BRANCH_NAME" >/dev/null 2>&1; then
        echo -e "${YELLOW}Remote branch exists${NC}"
        if ! ask_confirmation "⚠  Delete remote branch '${BRANCH_NAME}'?"; then
            echo -e "${RED}Aborted by user${NC}"
            return 2
        fi
        git push origin --delete "$BRANCH_NAME" 2>/dev/null || true
    fi

    # Create new branch
    echo -e "${BLUE}Creating branch: ${BRANCH_NAME}${NC}"
    git checkout -b "$BRANCH_NAME" || {
        echo -e "${RED}Error: Could not create branch${NC}"
        return 1
    }

    echo -e "${GREEN}✓ Created/switched to branch: ${BRANCH_NAME}${NC}"

    # Copy files from source to destination
    echo -e "${BLUE}Copying from ${SOURCE_DIR} to ${DEST_DIR}...${NC}"
    
    # Copy file or directory
    if [ -d "$SOURCE_DIR" ]; then
        # Source is a directory - ensure destination directory exists and copy contents
        mkdir -p "$DEST_DIR"
        cp -r "$SOURCE_DIR"/* "$DEST_DIR"/ || {
            echo -e "${RED}Error: Could not copy files${NC}"
            return 1
        }
    else
        # Source is a file - ensure parent directory exists and copy the file
        dest_dir=$(dirname "$DEST_DIR")
        if [ "$dest_dir" != "." ]; then
            mkdir -p "$dest_dir"
        fi
        cp "$SOURCE_DIR" "$DEST_DIR" || {
            echo -e "${RED}Error: Could not copy file${NC}"
            return 1
        }
    fi
    
    echo -e "${GREEN}✓ Files copied${NC}"

    # Check if there are any changes
    if [ -z "$(git status --porcelain)" ]; then
        echo -e "${YELLOW}No changes detected - skipping commit${NC}"
        git checkout main
        git branch -D "$BRANCH_NAME" 2>/dev/null
        return 2
    fi

    # Git add all changes
    echo -e "${BLUE}Adding changes...${NC}"
    git add . || {
        echo -e "${RED}Error: Could not add changes${NC}"
        return 1
    }

    echo -e "${GREEN}✓ Changes added${NC}"

    # Commit changes
    echo -e "${BLUE}Committing changes...${NC}"
    git commit -m "$COMMIT_MESSAGE" || {
        echo -e "${RED}Error: Could not commit changes${NC}"
        return 1
    }

    echo -e "${GREEN}✓ Changes committed${NC}"

    # Push branch
    echo -e "${BLUE}Pushing branch to remote...${NC}"
    if ! ask_confirmation "Push branch '${BRANCH_NAME}' to remote?"; then
        echo -e "${RED}Aborted by user${NC}"
        return 2
    fi
    
    git push -u origin "$BRANCH_NAME" || {
        echo -e "${RED}Error: Could not push branch${NC}"
        return 1
    }

    echo -e "${GREEN}✓ Branch pushed${NC}"

    # Create pull request
    echo -e "${BLUE}Creating pull request...${NC}"
    if ! ask_confirmation "Create pull request for '${BRANCH_NAME}'?"; then
        echo -e "${YELLOW}Skipped PR creation. Branch has been pushed.${NC}"
        return 2
    fi

    pr_command="gh pr create --title \"$PR_TITLE\" --body \"$PR_BODY\" --base main --head \"$BRANCH_NAME\""

    # Add labels if specified
    if [ -n "$PR_LABELS" ]; then
        pr_command="$pr_command --label \"$PR_LABELS\""
    fi

    pr_url=$(eval $pr_command 2>&1) || {
        echo -e "${RED}Error: Could not create pull request${NC}"
        echo -e "${YELLOW}Branch has been pushed. You can create PR manually.${NC}"
        return 1
    }
    
    # Store PR URL
    PR_URLS+=("${repo_name}|${pr_url}")
    
    echo -e "${GREEN}✓ Pull request created${NC}"
    echo -e "${GREEN}✓✓✓ Repository ${repo_name} processed successfully!${NC}"

    return 0
}

# Main execution
echo -e "${BLUE}Searching for gis-* repositories...${NC}"
echo ""

# Find all gis-* directories
for repo_dir in "$SCRIPT_DIR"/gis-*; do
    if [ -d "$repo_dir" ]; then
        repo_name=$(basename "$repo_dir")
        
        # Check if repo should be ignored
        skip_repo=false
        for ignore in "${IGNORE_REPOS[@]}"; do
            if [ "$repo_name" = "$ignore" ]; then
                echo -e "${YELLOW}Skipping ignored repository: ${repo_name}${NC}"
                skip_repo=true
                break
            fi
        done
        
        # Skip if in ignore list
        if [ "$skip_repo" = true ]; then
            continue
        fi
        
        # If SELECT_REPOS is defined, only process selected repos
        if [ ${#SELECT_REPOS[@]} -gt 0 ]; then
            found=false
            for select in "${SELECT_REPOS[@]}"; do
                if [ "$repo_name" = "$select" ]; then
                    found=true
                    break
                fi
            done
            
            # Skip if not in selection list
            if [ "$found" = false ]; then
                continue
            fi
        fi
        
        TOTAL_REPOS=$((TOTAL_REPOS + 1))

        process_repo "$repo_dir"
        result=$?

        if [ $result -eq 0 ]; then
            PROCESSED_REPOS=$((PROCESSED_REPOS + 1))
        elif [ $result -eq 2 ]; then
            SKIPPED_REPOS=$((SKIPPED_REPOS + 1))
        else
            FAILED_REPOS=$((FAILED_REPOS + 1))
            FAILED_REPO_NAMES+=("$(basename "$repo_dir")")
        fi
    fi
done

# Print summary
echo ""
echo -e "${BLUE}========================================${NC}"
echo -e "${BLUE}SUMMARY${NC}"
echo -e "${BLUE}========================================${NC}"
echo -e "Total repositories found: ${BLUE}${TOTAL_REPOS}${NC}"
echo -e "Successfully processed: ${GREEN}${PROCESSED_REPOS}${NC}"
echo -e "Skipped (dirty or no changes): ${YELLOW}${SKIPPED_REPOS}${NC}"
echo -e "Failed: ${RED}${FAILED_REPOS}${NC}"
echo ""

# Display created PR URLs
if [ ${#PR_URLS[@]} -gt 0 ]; then
    echo -e "${BLUE}========================================${NC}"
    echo -e "${BLUE}CREATED PULL REQUESTS${NC}"
    echo -e "${BLUE}========================================${NC}"
    for pr_entry in "${PR_URLS[@]}"; do
        repo_name="${pr_entry%%|*}"
        pr_url="${pr_entry#*|}"
        echo -e "${GREEN}✓${NC} ${repo_name}: ${pr_url}"
    done
    echo ""
fi

# Display failed repositories
if [ ${#FAILED_REPO_NAMES[@]} -gt 0 ]; then
    echo -e "${BLUE}========================================${NC}"
    echo -e "${BLUE}FAILED REPOSITORIES${NC}"
    echo -e "${BLUE}========================================${NC}"
    for repo_name in "${FAILED_REPO_NAMES[@]}"; do
        echo -e "${RED}✗${NC} ${repo_name}"
    done
    echo ""
fi

if [ $FAILED_REPOS -gt 0 ]; then
    exit 1
else
    echo -e "${GREEN}All repositories processed successfully!${NC}"
    exit 0
fi
