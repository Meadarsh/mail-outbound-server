#!/bin/bash
# Script to push mail-outbound-server to GitHub

echo "=== Pushing mail-outbound-server to GitHub ==="
echo ""

cd /root/mail-outbound-server

# Check if remote exists
if git remote get-url origin >/dev/null 2>&1; then
    echo "Remote 'origin' already configured"
else
    echo "Adding remote 'origin'..."
    git remote add origin git@github.com:Nikhilsethi7668/mail-outbound-server.git
fi

# Ensure we're on main branch
git branch -M main

# Push to GitHub
echo ""
echo "Pushing to GitHub..."
git push -u origin main

if [ $? -eq 0 ]; then
    echo ""
    echo "✅ Successfully pushed to GitHub!"
    echo "Repository: https://github.com/Nikhilsethi7668/mail-outbound-server"
else
    echo ""
    echo "❌ Push failed. Make sure:"
    echo "   1. The repository exists on GitHub"
    echo "   2. You have push access"
    echo "   3. SSH keys are configured"
    echo ""
    echo "To create the repository, go to:"
    echo "https://github.com/new"
    echo "Repository name: mail-outbound-server"
fi

