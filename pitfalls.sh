#!/bin/bash
# Common Pitfalls - Weekly reminder of team learnings
# Learns from past incidents and proactively warns

set -e

# ============================================
# CONFIGURATION
# ============================================

PITFALLS_DIR="./pitfalls"
CURRENT_WEEK=1

# ============================================
# PITFALL DATABASE
# ============================================

mkdir -p "$PITFALLS_DIR"

# Initialize pitfalls database if it doesn't exist
if [[ ! -f "$PITFALLS_DIR/database.json" ]]; then
    cat > "$PITFALLS_DIR/database.json" << 'EOF'
{
  "categories": {
    "database": {
      "name": "Database Migrations",
      "pitfalls": [
        {
          "dont": "Run migrations in production without testing staging first",
          "do": "Test migration on snapshot of prod data",
          "incident": "PROJ-456 broke prod because we missed a foreign key constraint"
        },
        {
          "dont": "Forget to add rollback script",
          "do": "Always create both up and down migrations",
          "incident": "Had to manually fix data when migration failed halfway"
        },
        {
          "dont": "Make schema changes without updating API docs",
          "do": "Update OpenAPI/Swagger specs with schema changes",
          "incident": "Frontend team used stale API docs and broke integration"
        }
      ]
    },
    "security": {
      "name": "Security & Authentication",
      "pitfalls": [
        {
          "dont": "Log sensitive data (passwords, tokens, PII)",
          "do": "Use log filtering/redaction for sensitive fields",
          "incident": "User passwords appeared in CloudWatch logs"
        },
        {
          "dont": "Store secrets in code or .env files in repo",
          "do": "Use secrets manager (AWS Secrets Manager, Vault, etc.)",
          "incident": "API key leaked in Git history"
        },
        {
          "dont": "Skip input validation on backend",
          "do": "Always validate + sanitize user input server-side",
          "incident": "SQL injection in search endpoint"
        }
      ]
    },
    "deployment": {
      "name": "Deployment & CI/CD",
      "pitfalls": [
        {
          "dont": "Deploy on Friday afternoon",
          "do": "Deploy early in the week when team is available",
          "incident": "Friday 4pm deploy broke prod, ruined weekend"
        },
        {
          "dont": "Skip smoke tests after deployment",
          "do": "Run automated smoke tests + manual spot checks",
          "incident": "Deployed broken build that passed CI but failed in prod"
        },
        {
          "dont": "Merge without CI passing",
          "do": "Enforce branch protection rules",
          "incident": "Broken tests merged, blocked everyone for 2 hours"
        }
      ]
    },
    "code-review": {
      "name": "Code Review",
      "pitfalls": [
        {
          "dont": "Approve without actually reading the code",
          "do": "Review thoroughly, ask questions, test locally if needed",
          "incident": "Performance regression slipped through quick approval"
        },
        {
          "dont": "Let PRs sit for days",
          "do": "Review within 24 hours, use auto-reminders",
          "incident": "Stale PR had merge conflicts, wasted dev time"
        },
        {
          "dont": "Merge your own PR without approval",
          "do": "Always require at least one reviewer",
          "incident": "Self-merged PR introduced critical bug"
        }
      ]
    },
    "testing": {
      "name": "Testing",
      "pitfalls": [
        {
          "dont": "Skip writing tests because 'it's a small change'",
          "do": "Write tests for every code change",
          "incident": "Small refactor broke edge case, no tests caught it"
        },
        {
          "dont": "Only test happy path",
          "do": "Test error cases, edge cases, boundary conditions",
          "incident": "Empty array input caused uncaught exception"
        },
        {
          "dont": "Ignore flaky tests",
          "do": "Fix or remove flaky tests immediately",
          "incident": "Ignored flaky test was hiding real failure"
        }
      ]
    }
  }
}
EOF
fi

# ============================================
# WEEKLY ROTATION
# ============================================

categories=(database security deployment code-review testing)
total_categories=${#categories[@]}
category_index=$(( (CURRENT_WEEK - 1) % total_categories ))
category="${categories[$category_index]}"

# ============================================
# GENERATE WEEKLY REMINDER
# ============================================

OUTPUT="/tmp/common-pitfalls-week-$CURRENT_WEEK.txt"

cat > "$OUTPUT" << EOF
⚠️  COMMON PITFALLS - Week $CURRENT_WEEK

This week's theme: $(jq -r ".categories.$category.name" "$PITFALLS_DIR/database.json")

────────────────────────────────────────────────

EOF

# Extract pitfalls for this category
jq -r ".categories.$category.pitfalls[] | 
\"🚫 Don't:\n   \(.dont)\n\n✅ Do:\n   \(.do)\n\n💡 Real example:\n   \(.incident)\n\n────────────────────────────────────────────────\n\"" \
"$PITFALLS_DIR/database.json" >> "$OUTPUT"

cat >> "$OUTPUT" << EOF

Remember: These are lessons we learned the hard way!

Questions? Ask in #engineering or check the runbook.

═══════════════════════════════════════════════
Generated on $(date '+%A, %B %d, %Y')
═══════════════════════════════════════════════
EOF

# Output
cat "$OUTPUT"

echo ""
echo "📧 To send this reminder:"
echo "   cat $OUTPUT | mail -s 'Weekly Pitfalls Reminder' team@example.com"
echo ""
echo "🔄 Next week: Update CURRENT_WEEK=$((CURRENT_WEEK + 1)) (or auto-increment)"
