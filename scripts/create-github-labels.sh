#!/bin/bash

# ============================================
# CONFIGURATION VARIABLES - Edit these as needed
# ============================================

# Define labels with name, color, and description
# Format: "name|color|description"
# Color should be hex code without the # (e.g., "0075ca" for blue)
LABELS=(
    "assign-reviewer|d93f0b|Assign an expert and lower knowledge reviewer to this PR"
)

# Repositories to ignore (leave empty to process all)
# Example: IGNORE_REPOS=("gis-demo-repo" "gis-test-repo")
IGNORE_REPOS=()

# Select specific repositories to process (leave empty to process all)
# Example: SELECT_REPOS=("gis-gateway" "gis-landing-zone")
SELECT_REPOS=()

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
TOTAL_LABELS_CREATED=0

# Array to store failed repository names
declare -a FAILED_REPO_NAMES

echo -e "${BLUE}========================================${NC}"
echo -e "${BLUE}GitHub Labels Creation Script${NC}"
echo -e "${BLUE}========================================${NC}"
echo ""
echo -e "${BLUE}Configuration:${NC}"
echo -e "  Labels to create: ${GREEN}${#LABELS[@]}${NC}"
if [ ${#IGNORE_REPOS[@]} -gt 0 ]; then
    echo -e "  Ignoring: ${YELLOW}${IGNORE_REPOS[*]}${NC}"
fi
if [ ${#SELECT_REPOS[@]} -gt 0 ]; then
    echo -e "  Selected: ${YELLOW}${SELECT_REPOS[*]}${NC}"
fi
echo ""

# Check if gh CLI is installed
if ! command -v gh &> /dev/null; then
    echo -e "${RED}Error: GitHub CLI (gh) is not installed${NC}"
    echo -e "${YELLOW}Install it from: https://cli.github.com/${NC}"
    exit 1
fi

# Function to create labels in a repository
create_labels() {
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
    
    # Get the remote repository name (org/repo format)
    remote_repo=$(gh repo view --json nameWithOwner -q .nameWithOwner 2>/dev/null)
    
    if [ -z "$remote_repo" ]; then
        echo -e "${RED}Error: Could not determine GitHub repository${NC}"
        return 1
    fi
    
    echo -e "${BLUE}GitHub Repository: ${remote_repo}${NC}"
    
    local labels_created=0
    local labels_updated=0
    local labels_skipped=0
    
    # Create each label
    for label_def in "${LABELS[@]}"; do
        # Parse label definition
        IFS='|' read -r label_name label_color label_description <<< "$label_def"
        
        echo -e "${BLUE}Processing label: ${label_name}${NC}"
        
        # Check if label already exists
        existing_label=$(gh label list --repo "$remote_repo" --limit 1000 --json name -q ".[] | select(.name == \"$label_name\") | .name" 2>/dev/null)
        
        if [ -n "$existing_label" ]; then
            # Label exists, update it
            echo -e "${YELLOW}  Label already exists, updating...${NC}"
            gh label edit "$label_name" \
                --repo "$remote_repo" \
                --color "$label_color" \
                --description "$label_description" 2>/dev/null && {
                echo -e "${GREEN}  ✓ Updated label: ${label_name}${NC}"
                labels_updated=$((labels_updated + 1))
            } || {
                echo -e "${RED}  ✗ Failed to update label: ${label_name}${NC}"
            }
        else
            # Label doesn't exist, create it
            gh label create "$label_name" \
                --repo "$remote_repo" \
                --color "$label_color" \
                --description "$label_description" 2>/dev/null && {
                echo -e "${GREEN}  ✓ Created label: ${label_name}${NC}"
                labels_created=$((labels_created + 1))
            } || {
                echo -e "${RED}  ✗ Failed to create label: ${label_name}${NC}"
            }
        fi
    done
    
    echo ""
    echo -e "${GREEN}Summary for ${repo_name}:${NC}"
    echo -e "  Created: ${GREEN}${labels_created}${NC}"
    echo -e "  Updated: ${YELLOW}${labels_updated}${NC}"
    
    TOTAL_LABELS_CREATED=$((TOTAL_LABELS_CREATED + labels_created))
    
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
        
        create_labels "$repo_dir"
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
echo -e "Skipped (not git repos): ${YELLOW}${SKIPPED_REPOS}${NC}"
echo -e "Failed: ${RED}${FAILED_REPOS}${NC}"
echo -e "Total labels created: ${GREEN}${TOTAL_LABELS_CREATED}${NC}"
echo ""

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
