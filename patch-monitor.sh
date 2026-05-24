#!/bin/bash

# =========================================================
# RSS Patch / Security Monitoring Script
# Sends alerts to ntfy.sh
# =========================================================

# -------------------------
# Configuration
# -------------------------

TOPIC="srijit-homelab-alerts"

SEEN_FILE="/tmp/rss_seen.txt"
LOG_FILE="/tmp/rss-monitor.log"

# Maximum saved articles
MAX_SEEN=500

# RSS / Atom feeds
FEEDS=(
"https://msrc.microsoft.com/update-guide/rss"
"https://www.askwoody.com/feed/"
"https://techcommunity.microsoft.com/t5/windows-release-health/rss-board?board.id=WindowsReleaseHealth"
"https://www.reddit.com/r/sysadmin/.rss"
)

# Keywords to monitor
KEYWORDS=(
"rc4"
"kerberos"
"authentication failure"
"encryption"
"known issue"
"bsod"
"outage"
"critical vulnerability"
"failed update"
"cve-"
"zero-day"
"privilege escalation"
"remote code execution"
"domain controller"
"windows update issue"
"security update"
"patch tuesday"
"authentication outage"
"ransomware"
)
# -------------------------
# Initial Setup
# -------------------------

touch "$SEEN_FILE"
touch "$LOG_FILE"

echo "==================================================" >> "$LOG_FILE"
echo "$(date) Starting RSS monitoring run" >> "$LOG_FILE"

# -------------------------
# Process Each Feed
# -------------------------


for FEED in "${FEEDS[@]}"
do
    echo "$(date) Checking feed: $FEED" >> "$LOG_FILE"

    CONTENT=$(curl -L -s \
        -A "Mozilla/5.0" \
        --connect-timeout 15 \
        --max-time 30 \
        "$FEED")

    if [ -z "$CONTENT" ]; then
        echo "$(date) ERROR: Empty response from $FEED" >> "$LOG_FILE"
        continue
    fi

    # Convert XML into single lines
    echo "$CONTENT" | tr '\n' ' ' | \
    sed 's:</item>:</item>\n:g' | \
    sed 's:</entry>:</entry>\n:g' | \
    while read -r ENTRY
    do

        # Extract title
        TITLE=$(echo "$ENTRY" | \
            sed -n 's:.*<title[^>]*>\(.*\)</title>.*:\1:p' | \
            sed 's/<[^>]*>//g')

        # Extract RSS link
        LINK=$(echo "$ENTRY" | \
            sed -n 's:.*<link>\(.*\)</link>.*:\1:p')

        # Extract Atom href link
        if [ -z "$LINK" ]; then
            LINK=$(echo "$ENTRY" | \
                sed -n 's:.*<link[^>]*href="\([^"]*\)".*:\1:p')
        fi

        # Extract description/summary/content
        DESCRIPTION=$(echo "$ENTRY" | \
            sed -n 's:.*<description[^>]*>\(.*\)</description>.*:\1:p')

        if [ -z "$DESCRIPTION" ]; then
            DESCRIPTION=$(echo "$ENTRY" | \
                sed -n 's:.*<summary[^>]*>\(.*\)</summary>.*:\1:p')
        fi

        # Skip invalid entries
        if [ -z "$TITLE" ] || [ -z "$LINK" ]; then
            continue
        fi

        echo "$(date) Parsed: $TITLE" >> "$LOG_FILE"

        # Skip already processed
        if grep -qF "$LINK" "$SEEN_FILE"; then
            continue
        fi

        SEARCH_TEXT=$(echo "$TITLE $DESCRIPTION" | \
            tr '[:upper:]' '[:lower:]')

        MATCHED=0
        MATCH_KEYWORD=""

        for KEYWORD in "${KEYWORDS[@]}"
        do
            if echo "$SEARCH_TEXT" | grep -qi "$KEYWORD"; then
                MATCHED=1
                MATCH_KEYWORD="$KEYWORD"
                break
            fi
        done

        # Send notification
        if [ "$MATCHED" -eq 1 ]; then

            echo "$(date) ALERT: [$MATCH_KEYWORD] $TITLE" >> "$LOG_FILE"

            curl -s \
                -H "Title: Patch/Security Alert" \
                -H "Priority: urgent" \
                -H "Tags: warning,computer" \
                -d "Keyword: $MATCH_KEYWORD

$TITLE

$LINK" \
                "https://ntfy.sh/$TOPIC" >/dev/null

        fi

        # Save processed link
        echo "$LINK" >> "$SEEN_FILE"

    done

done
# -------------------------
# Cleanup old entries
# -------------------------

tail -n "$MAX_SEEN" "$SEEN_FILE" > /tmp/rss_seen_new.txt
mv /tmp/rss_seen_new.txt "$SEEN_FILE"

echo "$(date) RSS monitoring completed" >> "$LOG_FILE"
curl -s \
  -H "Title: RSS Monitor Heartbeat" \
  -H "Priority: low" \
  -d "RSS monitoring completed successfully at $(date)" \
  "https://ntfy.sh/$TOPIC" >/dev/null
