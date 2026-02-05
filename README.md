# Common Pitfalls ⚠️

Learn from past mistakes! Weekly reminders of team learnings to prevent repeating incidents.

## What It Does

- **Weekly themes:** Database, Security, Deployment, Code Review, Testing
- **Real examples:** Actual incidents that happened to your team
- **Actionable advice:** Clear "Don't" vs "Do" guidance
- **Rotating schedule:** Different topic each week (5-week cycle)

## Quick Start

```bash
curl -O https://raw.githubusercontent.com/gianramirez/common-pitfalls/master/pitfalls.sh
chmod +x pitfalls.sh

# Run it
./pitfalls.sh
```

## Example Output

```
⚠️  COMMON PITFALLS - Week 1

This week's theme: Database Migrations

────────────────────────────────────────────────

🚫 Don't:
   Run migrations in production without testing staging first

✅ Do:
   Test migration on snapshot of prod data

💡 Real example:
   PROJ-456 broke prod because we missed a foreign key constraint

────────────────────────────────────────────────

🚫 Don't:
   Forget to add rollback script

✅ Do:
   Always create both up and down migrations

💡 Real example:
   Had to manually fix data when migration failed halfway
```

## Customization

### Add Your Own Pitfalls

Edit `pitfalls/database.json`:

```json
{
  "categories": {
    "your-category": {
      "name": "Your Category Name",
      "pitfalls": [
        {
          "dont": "What not to do",
          "do": "What to do instead",
          "incident": "Real incident from your team"
        }
      ]
    }
  }
}
```

### Built-in Categories

1. **Database Migrations** - Schema changes, rollbacks
2. **Security & Authentication** - Secrets, validation, logging
3. **Deployment & CI/CD** - Timing, testing, processes
4. **Code Review** - Approval discipline, response time
5. **Testing** - Coverage, edge cases, flaky tests

## Scheduling

### Weekly Reminder (Clawdbot)

```bash
clawdbot cron add \
  --name "Common Pitfalls Reminder" \
  --cron "0 10 * * MON" \
  --tz "America/New_York" \
  --session isolated \
  --message "Send this week's common pitfalls reminder" \
  --deliver \
  --channel last
```

### Standard Cron

```bash
# crontab -e
0 10 * * MON /path/to/pitfalls.sh | mail -s "Weekly Pitfalls" team@example.com
```

### Slack Integration

```bash
# Post to Slack channel
./pitfalls.sh | slack-cli chat send \
  --channel "#engineering" \
  --text "$(cat /tmp/common-pitfalls-week-*.txt)"
```

## Advanced Usage

### Auto-increment Weeks

Add to script:

```bash
# Store current week
WEEK_FILE=".current_week"
if [[ -f "$WEEK_FILE" ]]; then
    CURRENT_WEEK=$(cat "$WEEK_FILE")
else
    CURRENT_WEEK=1
fi

# Increment for next run
echo $((CURRENT_WEEK + 1)) > "$WEEK_FILE"
```

### Incident-Based Learning

After a production incident:

1. Document what went wrong
2. Add to `database.json` under relevant category
3. It'll appear in the next rotation!

### Onboarding Material

Export all pitfalls as a guide:

```bash
jq -r '.categories | to_entries[] | 
  "## \(.value.name)\n\n" + 
  (.value.pitfalls | map("- ❌ **Don't:** \(.dont)\n  ✅ **Do:** \(.do)\n  💡 *\(.incident)*\n") | join("\n"))' \
  pitfalls/database.json > onboarding-pitfalls.md
```

## Integration Ideas

### PR Comments

```bash
# GitHub Action: Comment on PRs with relevant pitfalls
- name: Check for common pitfalls
  run: |
    if git diff --name-only | grep -q "migrations/"; then
      gh pr comment ${{ github.event.pull_request.number }} \
        --body "⚠️ Migration detected! Remember to test on staging first..."
    fi
```

### Pre-commit Hook

```bash
# .git/hooks/pre-commit
#!/bin/bash
if git diff --cached --name-only | grep -q "migrations/"; then
    echo "⚠️  Reminder: Test migration on staging first!"
    echo "Press Enter to continue or Ctrl+C to abort"
    read
fi
```

### Team Dashboard

```bash
# Generate HTML dashboard
./pitfalls.sh --format html > pitfalls.html
# Host on internal wiki
```

## TODO

- [ ] **Customize categories** - Add your team's specific areas
- [ ] **Fill in incidents** - Replace examples with real team incidents
- [ ] **Schedule delivery** - Set up cron or Clawdbot job
- [ ] **Integrate with postmortems** - Auto-add from incident reports
- [ ] **Track effectiveness** - Did incidents decrease?

## Why It Works

**Spaced repetition:** Same topics every 5 weeks = better retention

**Real examples:** Team recognizes actual incidents they experienced

**Proactive:** Prevents problems vs. reacting to them

**Low friction:** Takes 30 seconds to read, prevents hours of debugging

## Contributing

Pull requests welcome! Share your team's learnings:

- New categories
- Better examples
- Integration scripts
- Analytics/tracking

## License

MIT

---

**Those who forget the past are doomed to repeat it** 🔁
