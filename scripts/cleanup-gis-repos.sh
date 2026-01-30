#!/bin/bash

# ============================================
# CONFIGURATION VARIABLES - Edit these as needed
# ============================================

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
TOTAL_BRANCHES_DELETED=0

# Array to store failed repository names
declare -a FAILED_REPO_NAMES

echo -e "${BLUE}========================================${NC}"
echo -e "${BLUE}GIS Repository Cleanup Script${NC}"
echo -e "${BLUE}========================================${NC}"
echo ""
echo -e "${BLUE}Configuration:${NC}"
if [ ${#IGNORE_REPOS[@]} -gt 0 ]; then
    echo -e "  Ignoring: ${YELLOW}${IGNORE_REPOS[*]}${NC}"
fi
if [ ${#SELECT_REPOS[@]} -gt 0 ]; then
    echo -e "  Selected: ${YELLOW}${SELECT_REPOS[*]}${NC}"
fi
echo ""

# Function to cleanup a repository
cleanup_repo() {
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
    
    # Get current branch
    current_branch=$(git branch --show-current)
    echo -e "${BLUE}Current branch: ${current_branch}${NC}"
    
    # Checkout to main branch
    if [ "$current_branch" != "main" ]; then
        echo -e "${BLUE}Switching to main branch...${NC}"
        git checkout main || {
            echo -e "${RED}Error: Could not checkout main branch${NC}"
            return 1
        }
        echo -e "${GREEN}✓ Switched to main branch${NC}"
    else
        echo -e "${GREEN}✓ Already on main branch${NC}"
    fi
    
    # Pull latest changes
    echo -e "${BLUE}Pulling latest changes...${NC}"
    git pull || {
        echo -e "${RED}Error: Could not pull latest changes${NC}"
        return 1
    }
    echo -e "${GREEN}✓ Pulled latest changes${NC}"
    
    # Fetch and prune
    echo -e "${BLUE}Running git fetch --prune --all...${NC}"
    git fetch --prune --all || {
        echo -e "${RED}Error: Could not fetch and prune${NC}"
        return 1
    }
    echo -e "${GREEN}✓ Fetched and pruned remote branches${NC}"
    
    # Remove local branches that are merged
    echo -e "${BLUE}Removing merged local branches...${NC}"
    
    # Get list of merged branches (excluding main and current branch)
    merged_branches=$(git branch --merged main | grep -v "^\*" | grep -v "main" | grep -v "master" | sed 's/^[ \t]*//')
    
    local branches_deleted=0
    
    if [ -n "$merged_branches" ]; then
        while IFS= read -r branch; do
            if [ -n "$branch" ]; then
                echo -e "${YELLOW}  Deleting branch: ${branch}${NC}"
                git branch -d "$branch" && {
                    branches_deleted=$((branches_deleted + 1))
                } || {
                    echo -e "${RED}  Failed to delete branch: ${branch}${NC}"
                }
            fi
        done <<< "$merged_branches"
        
        if [ $branches_deleted -gt 0 ]; then
            echo -e "${GREEN}✓ Deleted ${branches_deleted} merged branch(es)${NC}"
            TOTAL_BRANCHES_DELETED=$((TOTAL_BRANCHES_DELETED + branches_deleted))
        fi
    else
        echo -e "${YELLOW}No merged branches to delete${NC}"
    fi
    
    echo -e "${GREEN}✓✓✓ Repository ${repo_name} cleaned up successfully!${NC}"
    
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
        
        cleanup_repo "$repo_dir"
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
echo -e "Total merged branches deleted: ${GREEN}${TOTAL_BRANCHES_DELETED}${NC}"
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
    echo -e "${GREEN}All repositories cleaned up successfully!${NC}"
    exit 0
fi
