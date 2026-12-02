#!/usr/bin/env bash

set -euo pipefail

usage() {
  printf 'Usage: JIRA_API_TOKEN=... %s ISSUE-KEY\n' "$0" >&2
  printf 'Optional overrides: JIRA_BASE_URL, JIRA_EMAIL\n' >&2
  exit 2
}

if [[ $# -ne 1 ]]; then
  usage
fi

issue_key=$1
if [[ ! $issue_key =~ ^[A-Za-z][A-Za-z0-9_]*-[0-9]+$ ]]; then
  printf 'Error: invalid Jira issue key: %s\n' "$issue_key" >&2
  usage
fi

JIRA_BASE_URL=${JIRA_BASE_URL:-https://priya51022.atlassian.net}
JIRA_EMAIL=${JIRA_EMAIL:-priya51022@gmail.com}
JIRA_API_TOKEN=${JIRA_API_TOKEN:-${JIRA_TOKEN:-}}
: "${JIRA_API_TOKEN:?Error: set JIRA_API_TOKEN to your Atlassian API token}"

if [[ ! $JIRA_BASE_URL =~ ^https:// ]]; then
  printf 'Error: JIRA_BASE_URL must use HTTPS\n' >&2
  exit 2
fi

if [[ $JIRA_EMAIL == *[$'\r\n"\\']* || $JIRA_API_TOKEN == *[$'\r\n"\\']* ]]; then
  printf 'Error: email and API token must not contain quotes, backslashes, or newlines\n' >&2
  exit 2
fi

base_url=${JIRA_BASE_URL%/}

# Read credentials through curl's config input instead of exposing them in its command-line arguments.
printf 'user = "%s:%s"\n' "$JIRA_EMAIL" "$JIRA_API_TOKEN" |
  curl --config - \
    --silent \
    --show-error \
    --fail-with-body \
    --request GET \
    --url "${base_url}/rest/api/3/issue/${issue_key}" \
    --header 'Accept: application/json'
